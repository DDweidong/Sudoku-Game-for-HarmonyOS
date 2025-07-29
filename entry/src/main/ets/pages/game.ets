import {formatSeconds ,isSudokuComplete} from '../utils/common'
import gameItem from '../viewsModel/gameItem'
import { webSocket } from '@kit.NetworkKit';
import {gameHttpUtils} from '../utils/network/gameHttpUtils'
import {playersHttpUtils} from '../utils/network/playersHttpUtils'
import {chessItem} from '../viewsModel/chessItem'
import {ResultModel} from '../viewsModel/ResultModel'

//类型接口
interface linkItem{
  name:string
  isReady:boolean
}

interface message{
  isGame:boolean
  rank:number
  linkPlayers:linkItem[]
}


//*****************************************************，网络匹配，客户端对象
let wsSocket = webSocket.createWebSocket();

// 跳转页面入口函数
@Builder
export function gameBuilder() {
  game();
}

//空白棋盘显示
function showNull():chessItem[]{
  return Array(81).fill(null).map(():chessItem => ({
    content:0,
    null:true
  }));
}
//计数器ID
let timeID:number=0;

//自定义弹窗，退出时
@CustomDialog
struct CustomDialogExample {
  //
  @Link textValue: boolean;
  @Consume isOut: boolean;
  //
  controller?: CustomDialogController;
  cancel: () => void = () => {
  }
  confirm: () => void = () => {
  }
  build() {
    Column() {
      Text('确认退出游戏')
        .fontSize(30)
        .height(75)
      //
      Text('默认未完成挑战...').fontSize(18).margin({bottom:8})
      //
      Row(){
        Button('取消')
          .onClick(() => {
            if (this.controller != undefined) {
              this.controller.close();
            }
          })
          .backgroundColor(Color.Green)
          .width(110)
          .margin(10)

        Button('确定')
          .onClick(() => {
            if (this.controller != undefined) {
              this.textValue=true
              this.isOut = this.textValue;
              this.controller.close();
            }
          })
          .width(110)
          .margin(10)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .padding(12)
  }
}

//空白棋盘显示
let exa:chessItem[]=showNull()

@Component
struct game {
  pathStack: NavPathStack = new NavPathStack(); //路由

  @State pageParam:gameItem={gameModel:0,gameEasy:0,Id:'',Name:''} //默认传递的参数
  @State gameModel:number=0;//游戏模式，0，1，2 ; 单人，网络，蓝牙
  @State gameEasy:number=0;//游戏难度，0，1，2，3
  //ID
  @State Id: string ='';
  //名字
  @State Name: string ='';
  //数独内容
  @State content:chessItem[]=exa  //默认棋盘内容
  //连接玩家栏  [{name:'东东东东',isReady:true},{name:'东东东东',isReady:false},{name:'东东东东',isReady:true}]
  @State linkPlayers:linkItem[]=[]
  //
  @State @Watch('onGameUpdated') isGame:boolean=false //是否正在比赛,就是全部玩家都准备了后,才开始比赛 ****** 监听,网络模式
  @State isReady:boolean=false //个人是否准备
  //是否退出游戏
  @Provide isOut: boolean=false
  @State textValue:boolean=false//弹窗使用附带
  //计数器
  @State second:number=0 //秒数
  @State showTime:string='00:00:00' //显示时间
  //是否绑定，webSocket相关事件
  @State eventHandleBinded:boolean=false
  @State url:string="ws://10.0.2.2:8080/game/match/";
  //网络对局排名,返回逻辑有这样，单人和蓝牙，也要使用
  @State rank:number=-1
  //记录测试数据
  @State msgHistory:string=''
  //退出时，利用棋盘部分，显示信息，默认棋盘还在
  @State showMessage:boolean=false
  //显示提示信息
  @State showError:boolean=false
  //是否显示答案
  @State showAnswer:boolean=false
  @State answer:chessItem[]=[]  //答案

  //弹窗控制
  dialogController: CustomDialogController | null = new CustomDialogController({
    builder: CustomDialogExample({
      cancel: ()=> { this.onCancel(); },
      confirm: ()=> { this.onAccept(); },
      textValue: this.textValue
    }),
    cancel: this.existApp,
    autoCancel: true,
    onWillDismiss:(dismissDialogAction: DismissDialogAction)=> {
      console.info("reason=" + JSON.stringify(dismissDialogAction.reason))
      console.info("dialog onWillDismiss")
      if (dismissDialogAction.reason == DismissReason.PRESS_BACK) {
        dismissDialogAction.dismiss();
      }
      if (dismissDialogAction.reason == DismissReason.TOUCH_OUTSIDE) {
        dismissDialogAction.dismiss();
      }
    },
    onDidDisappear:()=>{//退出游戏页面*******************************
      if(this.isOut){
        //关闭连接
        wsSocket.close()
        //关闭计时器
        this.closeCount()
        //退出该页面
        this.pathStack.pop()
      }
    },
    alignment: DialogAlignment.Center,
    offset: { dx: 0, dy: -20 },
    customStyle: false,
    cornerRadius: 20,
    width: 300,
    height: 190,
    borderWidth: 1,
    //borderStyle: BorderStyle.Dashed,//使用borderStyle属性，需要和borderWidth属性一起使用
    borderColor: Color.White,//使用borderColor属性，需要和borderWidth属性一起使用
    backgroundColor: Color.White,
    shadow: ({ radius: 20, color: Color.Grey, offsetX: 50, offsetY: 0}),
  })
  onCancel() {
    console.info('Callback when the first button is clicked');
  }
  onAccept() {
    console.info('Callback when the second button is clicked');
  }
  existApp() {
    console.info('Click the callback in the blank area');
  }

  //棋盘初始化函数,并计时
  async initGame(){
    //请求游戏数据
    let gameUtil:gameHttpUtils=new gameHttpUtils()
    //单人模式，用校验用户
    if (this.gameModel===0){
      let playUtil:playersHttpUtils=new playersHttpUtils()
      await playUtil.setByIdHttpRequest(this.Name,this.Id).then((value)=>{
        console.log(value);
      }).catch(()=>{
        this.showMessage=true
        //可以直接退出,-1为默认，不能直接退出
        this.rank=-2
      })
    }
    //请求棋盘数据
    await gameUtil.getGameRequest(this.gameModel).then((value:ResultModel)=>{
      //赋值，渲染
      this.content=value.puzzle
      this.answer=value.solution
      //计时
      this.countUp()
    }).catch(()=>{
      this.showMessage=true
      //可以直接退出,-1为默认，不能直接退出
      this.rank=-2
    })

  }

  //校验数独函数
  isRight():boolean{
    //console.log(JSON.stringify(this.content))
    return isSudokuComplete(this.content)
  }

  //当网络模式，蓝牙模式，大家都准备好了，就开始比赛 ****** 监听状态
  onGameUpdated(propName: string): void { //每次服务端向客户端发信，到要重新赋值 isGame
    if(this.isGame){
      //棋盘初始化
      this.initGame()
    }
  }

  //计数
  countUp(){
    //每一秒
    timeID=setInterval(()=>{
      this.second++
      this.showTime=formatSeconds(this.second)
    },1000)
  }
  //关闭计数器
  closeCount(){
    //关闭计数器
    clearInterval(timeID)
  }

  //刚开始的准备函数,单人模式进来就开始计数，其他就数独页面先空白，准备好，再初始化 ******************
  readGame(){
    // 游戏准备
    if(this.gameModel==0){ //单人模式，进入游戏就开始计时,也要向数据库，新增用户
      //棋盘初始化
      this.isGame=true
    }
    else{  //对局模式，一全部准备，就开始****************监听
      //网络对局
      if(this.gameModel==1){
        let  encodedName = encodeURIComponent(this.Name);
        this.url=this.url+this.gameEasy+'/' +encodedName+'/'+this.Id
        //连接服务器
        this.connect2Server()
      }
      else { //蓝牙模式

      }

    }
  }

  //单人模式，结束逻辑
  async  singleOver(){
    //停止计时
    this.closeCount()
    //存数据库等
    let gameUtil:gameHttpUtils=new gameHttpUtils()
    //
    let grade= Math.floor(this.second / 60);
    await gameUtil.setHttpRequest(this.gameModel,this.Id,grade).then(()=>{
      //可以直接退出,-1为默认，不能直接退出
      this.rank=1 //成功完成
    }).catch(()=>{
      this.showMessage=true
      //可以直接退出,-1为默认，不能直接退出
      this.rank=-2
    })

  }

  //显示答案函数
  showSolution(){
    if(!this.showAnswer){
      this.showAnswer=true
      //可以直接退出
      this.rank=-2
      //停止计时
      this.closeCount()
    }
  }

  //绑定事件处理程序
  bindEventHandle() {
    //如果已绑定就退出
    if(this.eventHandleBinded) {
      return
    }

    //连接打开***********************
    wsSocket.on('open', (err,value) => {
      //this.msgHistory += "连接打开:status:" + value + "\r\n"
    });

    //收到消息时的处理***********************
    wsSocket.on('message', (err,value) => {
      let ori = "" + value
      let data:message;
      try {
        data = JSON.parse(ori); // 尝试将消息解析为JSON对象
      } catch (error) {
        console.error('消息解析错误:', error);
        return;
      }
      //赋值
      if (data.isGame !== undefined) {
        this.isGame = data.isGame; // 解构赋值给isGame
      }
      if (data.linkPlayers !== undefined) {
        this.linkPlayers = data.linkPlayers; // 解构赋值给linkPlayers
      }
      if (data.rank !== undefined) {
        this.rank = data.rank; // 解构赋值给rank
        // 显示名次信息
      }

    });

    //错误事件处理***********************
    wsSocket.on('error', (err) => {
      this.msgHistory += "异常:" + JSON.stringify(err) + "\r\n"
      //退出页面
      this.showMessage=true // 显示信息
      //可以直接退出
      this.rank=-2
      /* 自动退出有bug,提前退出会错
      setTimeout(()=>{
        this.pathStack.pop()
      },1000)*/

    });

    this.eventHandleBinded = true
  }

  //发, 准备消息 ,到服务端。 消息格式：{"ID":"e8c93cfe-be7c-4a40-91d9-93442734cec2","isReady":true}
  sendMsg2Server() {
    this.isReady=true
    // 转换为 JSON 字符串并发送
    wsSocket.send(JSON.stringify({"ID":this.Id,"isReady":true}));
  }
  //发, 结束消息, 到服务端。 消息格式：{"ID":"e8c93cfe-be7c-4a40-91d9-93442734cec2","type":2,"grade":20,"isOver":true}
  sendOver2Server() {
    //停止计时
    this.closeCount()
    //成绩，分钟取整
    let grade= Math.floor(this.second / 60);
    // 转换为 JSON 字符串并发送
    wsSocket.send(JSON.stringify({"ID":this.Id,"type":this.gameEasy,"grade":grade,"isOver":true}));
  }

  //连接服务端
  connect2Server() {
    this.bindEventHandle()

    wsSocket.connect(this.url)
      .then(() => {

      }).catch((err:string) => {
        console.error("connect fail, error:" + JSON.stringify(err))
    });
  }

  build() { //连接，请求
    NavDestination() {
      //蓝牙对局，暂不开发，不使用真机调试
     if (this.gameModel!==2){
       List(){
         //连接栏
         if(this.gameModel!==0){
           ListItem(){
             Column(){
               Text(this.isGame?'玩家:':'匹配中...').fontSize(20).fontWeight(600).width('100%').margin({bottom:5}).padding({left:5})
               Row(){
                 Row(){
                   ForEach(this.linkPlayers,(item:linkItem)=>{
                     Text(item.name)
                       .textAlign(TextAlign.Center)
                       .wordBreak(WordBreak.BREAK_ALL)
                       .textOverflow({overflow:TextOverflow.Ellipsis})
                       .maxLines(1)
                       .fontSize(16)
                       .width(72)
                       .height(35)
                       .fontColor(item.isReady?Color.White:Color.Black)
                       .backgroundColor(item.isReady?'#1055e1':'#F1F3F5')
                       .borderRadius(15)
                       .margin({right:'8vp',bottom:'8vp'})
                       .padding({top:5,bottom:5,right:9,left:9})
                   })

                 }
                 //准备按钮
                 Button(this.isReady?'已准备':'准备')
                   .fontSize(17)
                   .height(33)
                   .backgroundColor(this.isReady?Color.Green:'#b7c844')
                   .onClick(()=>{
                     if(!this.isGame && !this.isReady && this.linkPlayers.length!==0){ //当准备了就向服务端发消息，服务器受到，就向连接了的机发消息(监听)，再作出改变...开始游戏
                       this.sendMsg2Server()
                     }
                   })
               }
               .padding({right:15,left:10,bottom:5,top:8})
               .width('100%')
               .height(50)
               .justifyContent(FlexAlign.SpaceBetween)
               .alignItems(VerticalAlign.Center)
             }
           }
         }
         //状态栏
         ListItem(){
           Row(){
             Row(){
               Text('用时:').fontSize(20).fontWeight(600).margin({bottom:8,right:5})
               Text( this.showTime).fontSize(20)
             }
             //显示答案
             Row(){
               Button('答案')
                 .fontSize(17)
                 .height(33)
                 .backgroundColor(Color.Green)
                 .margin({right:10})
                 .onClick(()=>{
                   if(this.gameModel==0){ //单人模式
                     this.showSolution()
                   }
                   if(this.gameModel==1){ //网络对局
                     if(this.isGame){
                       this.showSolution()
                       //关闭连接
                       wsSocket.close()
                     }
                   }
                 })
               //退出游戏
               Button('退出游戏')
                 .fontSize(17)
                 .height(33)
                 .backgroundColor('#b7c844')
                 .onClick(()=>{
                   if (this.dialogController != null) {
                     if(this.rank===-1){
                       this.dialogController.open();
                     }else { // 完成了比赛，可以直接退出
                       this.pathStack.pop()
                     }
                   }
                 })
             }

           }
           .padding({bottom:18,right:15,top:12,left:5})
           .width('100%')
           .height(50)
           .justifyContent(FlexAlign.SpaceBetween)
           .alignItems(VerticalAlign.Center)
           .border({
             width:{bottom:1},
             color:{bottom:'#dcd3d3'},
             style:{bottom:BorderStyle.Solid}
           })

         }
         //内容界面
         if(this.showMessage){
           if(this.rank<=0){ //显示服务器异常信息
             ListItem(){
               Text('服务器异常，游戏开始失败').fontSize(26).fontWeight(600).margin({top:80,left:30,right:30}).textAlign(TextAlign.Center)
             }
           }

         }else { //数独界面
           ListItem(){
             Grid() {
               ForEach(this.showAnswer&& this.answer.length!==0 ?this.answer:this.content,(item:chessItem,index:number)=>{
                 GridItem(){
                   //显示答案
                   if(this.showAnswer && this.answer.length!==0){
                     Text(item.content.toString())
                       .width(39)
                       .height(39)
                       .padding(0)
                       .textAlign(TextAlign.Center)
                       .fontSize(20)
                       .fontColor('#3d3e40')
                       .backgroundColor('#F1F3F5')
                   }else {
                     if(item.null){ //空，数独中要填写的部分
                       if(this.isGame){ //开始游戏了
                         TextInput({text:''})
                           .width(39)
                           .height(39)
                           .padding(0)
                           .textAlign(TextAlign.Center)
                           .type(InputType.Number)
                           .maxLength(1)
                           .fontSize(20)
                           .fontColor('#3d3e40')
                           .backgroundColor('#F1F3F5')
                           .onChange((value) => {  //填数字
                             if(typeof parseInt(value)==='number'){  //确保是数字
                               this.content[index].content=parseInt(value)
                             }

                           })
                       }else { //没开始比赛的空白棋盘
                         Text('')
                           .width(39)
                           .height(39)
                           .padding(0)
                           .textAlign(TextAlign.Center)
                           .fontSize(20)
                           .fontColor('#3d3e40')
                           .backgroundColor('#F1F3F5')
                       }
                     }
                     else { //非空，数独中不可改的默认部分
                       Text(item.content.toString())
                         .width(39)
                         .height(39)
                         .padding(0)
                         .textAlign(TextAlign.Center)
                         .fontSize(20)
                         .fontColor('#3d3e40')
                         .backgroundColor('#F1F3F5')
                     }
                   }

                 }
                 .border({
                   width:0.5,
                   color:Color.Black,
                   style:BorderStyle.Solid
                 })
                 .width(40)
                 .height(40)
                 .backgroundColor('#F1F3F5')
               })
             }
             .width(376)
             .height(376)
             .rowsGap(1)//*********************
             .columnsGap(1)
             .backgroundColor('#000')
             .border({
               width:1.5,
               color:Color.Black,
               style:BorderStyle.Solid
             })
             .rowsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr')
             .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr 1fr')
           }
           .padding({top:36,bottom:20,right:5,left:5})//***********************

           //确认按钮
           if(this.rank<=0){
             if(!this.showAnswer){
               ListItem(){
                 Row(){
                   Button('确认结果')
                     .margin({top:20,bottom:24})
                     .fontSize(33)
                     .backgroundColor('#b7c844')
                     .width(182)
                     .height(60)
                     .borderRadius(30)
                     .onClick(()=>{
                       //校验结果正确，且已经进入游戏状态，发结束消息
                       if(this.isRight()){
                         if(this.isGame && this.gameModel===1 ){ //网络对局模式
                           this.sendOver2Server()
                         }
                         //单人模式
                         if(this.gameModel==0){
                           if(this.rank==-1){ //只能点一次
                             this.singleOver()
                           }
                         }
                         //蓝牙对局
                         if(this.gameModel==2){

                         }
                       }else { //显示错误信息
                         if(this.answer.length!==0){
                           this.showError=true
                           setTimeout(()=>{this.showError=false},1800)
                         }
                       }

                     })
                 }
                 .width('100%')
                 .justifyContent(FlexAlign.Center)

               }
             }
           }else { //成功比赛，显示名次
             ListItem(){
               Column({space:15}){
                 Text('恭喜完成比赛').fontSize(28).fontWeight(600)
                 Text('用时：'+this.showTime).fontSize(26).fontWeight(600)
                 if(this.gameModel!==0){ //单人模式不需要名次
                   Text('名次：'+this.rank.toString()).fontSize(24).fontWeight(600)
                 }
               }
               .justifyContent(FlexAlign.Center)
               .alignItems(HorizontalAlign.Center)
               .margin({top:30,left:80,right:80})
               .padding(20)
               .backgroundColor('#F1F3F5')
               .borderRadius(15)
             }
           }

           //提示信息
           if(this.showError){
             ListItem(){
               Row() {
                 Text(' 答案有误，请检查清楚哦!').fontSize(26).fontWeight(600)
               }
               .width("100%")
               .justifyContent(FlexAlign.Center)
             }
           }

         }

       }
       .padding({top:20,bottom:5})
     }

    }
    .hideTitleBar(true)
    .onReady((context: NavDestinationContext) => {
      //初始化
      this.pathStack = context.pathStack;
      this.pageParam =context.pathInfo.param as gameItem
      //获取参数
      this.gameModel=this.pageParam.gameModel
      this.gameEasy=this.pageParam.gameEasy
      this.Id=this.pageParam.Id
      this.Name=this.pageParam.Name
      //游戏准备
      this.readGame()
    })
    .onBackPressed(()=>{  //侧滑返回改写
      if (this.dialogController != null) {
        if(this.rank===-1){
          this.dialogController.open();
        }else { // 完成了比赛，可以直接退出
          this.pathStack.pop()
        }
      }
      return true
    })
  }
}