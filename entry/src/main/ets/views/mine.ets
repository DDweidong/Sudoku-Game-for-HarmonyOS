import { playersHttpUtils } from "../utils/network/playersHttpUtils";
import playerItem from "../viewsModel/playerItem"

@Builder
export default  function mineBuilder() {
  mine();
}

//数据持久化
PersistentStorage.persistProp('Name', "东");

//自定义弹窗
@CustomDialog
struct CustomDialogExample {
  //
  @Link textValue: string;
  @Consume inputValue: string;
  //
  controller?: CustomDialogController;
  cancel: () => void = () => {
  }
  confirm: () => void = () => {
  }
  build() {
    Column() {
      Text('更新ID值')
        .fontSize(30)
        .height(80)
      //
      TextInput({placeholder:'请输入新的ID值...',text: this.textValue}).margin({bottom:15})
        .onChange((value:string)=>{
          this.textValue = value;
        })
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
             if(this.textValue!==''){
               this.inputValue = this.textValue;
             }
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

@Component
struct mine {
  @State dayCount:number=50 //当天可挑战次数
  @State overCount:number=0  //以挑战次数
  @State winCount:number=0  //成功挑战次数
  //请求的数据
  @State content:playerItem={id:'',name:'',easy:0,difficult:0,common:0,count:0,hard:0,tot:0} //默认数据
  //数据持久化,应用ID
  @StorageLink('ID') Id: string ='';

  //数据持久化
  @StorageLink('Name') Name: string ='';
  //名字值
  @Provide inputValue: string = this.Name
  @State textValue: string = ''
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
    onDidDisappear:()=>{
      this.Name=this.inputValue//持久化ID数据
    },
    alignment: DialogAlignment.Center,
    offset: { dx: 0, dy: -20 },
    customStyle: false,
    cornerRadius: 20,
    width: 300,
    height: 230,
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

  //请求数据
  async aboutToAppear(): Promise<void> {
    let PlayerUtil:playersHttpUtils=new playersHttpUtils()
    await PlayerUtil.getByIdHttpRequest(this.Id).then((value:playerItem)=>{
      this.content=value
      //
      this.overCount=this.content.tot
      this.winCount=this.content.count
    })

  }


  build() {
    Scroll() {
      Column({ space: 12 }) {
        //游戏图标
        Column({space:12}){
          Image($r('app.media.foreground'))
            .backgroundColor('#fff')
            .borderRadius('45vp')
            .objectFit(ImageFit.Contain)
            .width('154vp')
            .height('154vp')
            .border({
              width:'1vp',
              color:'#e3bbbb',
              style:BorderStyle.Solid
            })
          Row(){
            Text('昵称: '+this.inputValue).fontSize(42).fontWeight(600).fontStyle(FontStyle.Italic).margin({right:'24vp'})
            Image($r('app.media.menu')).width(21).height(21)
              .onClick(()=>{
                if (this.dialogController != null) {
                  this.dialogController.open();
                }
              })
          }
          Text(' —— 数独不孤独，你我来相逐；纵横九宫格，雄才天下合').fontSize(14).fontColor("#c1b7bb").fontStyle(FontStyle.Italic)
        }
        .margin({top:'10vp'})
        //内容
        List({ space: 26 }) {
          //
          ListItem(){
            Row(){
              Text('已挑战次数：').fontSize(20)
              Text(this.overCount.toString()+' 次').fontSize(18)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .padding({top:'5vp',bottom:'5vp',right:'20vp',left:'15vp'})
          .width('100%')
          .backgroundColor('#ffffff')
          .borderRadius('10vp')
          .height('48vp')

          ListItem(){
            Row(){
              Text('成功过关次数：').fontSize(20)
              Text(this.winCount.toString()+' 次').fontSize(18)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .padding({top:'5vp',bottom:'5vp',right:'20vp',left:'15vp'})
          .width('100%')
          .backgroundColor('#ffffff')
          .borderRadius('10vp')
          .height('48vp')



        }
        .scrollBar(BarState.Off)
        .width('100%')
        .margin({top:'24vp'})
        .padding({
          top: '4vp',
          bottom: '4vp'
        })
        //
        Blank()
      }
      .padding('26vp')
      .width('100%')
      .height('68%')
    }

  }
}