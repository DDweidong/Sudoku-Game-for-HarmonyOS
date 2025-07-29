import gameItem from '../viewsModel/gameItem'
import { BusinessError } from '@kit.BasicServicesKit';
import { AAID } from '@kit.PushKit';

//数据持久化
PersistentStorage.persistProp('ID', "");

//自定义弹窗
@CustomDialog
struct CustomDialogExample {
  //
  controller?: CustomDialogController;
  cancel: () => void = () => {
  }
  confirm: () => void = () => {
  }
  build() {
    Column() {
      Text('提示')
        .fontSize(28)
        .height(55)
      //
      Text('蓝牙对局尚未开启，敬请期待 !').fontSize(20).margin({bottom:8,top:8}).fontStyle(FontStyle.Italic)
    }
    .padding(12)
  }
}

@Component
export default struct main {
  @State gameModel:number=0;//游戏模式，0，1，2
  @State gameEasy:number=0;//游戏难度，0，1，2，3

  //数据持久化,应用ID
  @StorageLink('ID') Id: string ='';
  //名字
  @StorageLink('Name') Name: string ='';

  aboutToAppear(): void {
    //获取应用唯一标识符
    try {
      AAID.getAAID((err: BusinessError, data: string) => {
        if (err) {

        } else {
          this.Id=data
        }
      });
    }
    catch (err) {
      let e: BusinessError = err as BusinessError;
    }
  }

  //路由跳转
  @Link pathStack:NavPathStack

  //弹窗控制
  dialogController: CustomDialogController | null = new CustomDialogController({
    builder: CustomDialogExample({
      cancel: ()=> { this.onCancel(); },
      confirm: ()=> { this.onAccept(); }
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
    onDidDisappear:()=>{ },
    alignment: DialogAlignment.Center,
    offset: { dx: 0, dy: -20 },
    customStyle: false,
    cornerRadius: 20,
    width: 300,
    height: 135,
    borderWidth: 1,
    //borderStyle: BorderStyle.Dashed,//使用borderStyle属性，需要和borderWidth属性一起使用
    borderColor: Color.White,//使用borderColor属性，需要和borderWidth属性一起使用
    backgroundColor: Color.White,
    //shadow: ({ radius: 20, color: Color.Grey, offsetX: 50, offsetY: 0}),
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


  build() {
    Column(){
      Row(){
        Row(){
          Image($r('app.media.foreground'))
            .backgroundColor('#fff')
            .borderRadius('10vp')
            .objectFit(ImageFit.Contain)
            .width('51vp')
            .height('51vp')
            .border({
              width:'1vp',
              color:'#e3bbbb',
              style:BorderStyle.Solid
            })
          Text('数独游戏').fontSize(35).fontWeight(600).margin({left:'15vp'})
        }

        Text('')
      }
      .margin({bottom:'20vp'})
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)

      Column(){
        Text('游戏模式:')
          .fontSize(24)
          .fontWeight(500)
          .margin({bottom:'10vp'})

        Column({space:10}){
          Button('单人模式')
            .width('100%')
            .backgroundColor(this.gameModel==0?'#a59f6':'#8bb1b1')
            .fontColor(this.gameModel==0?Color.White:'#1a2020')
            .fontSize(18)
            .onClick(()=>{this.gameModel=0})

          Button('网络对局')
            .width('100%')
            .backgroundColor(this.gameModel==1?'#a59f6':'#8bb1b1')
            .fontColor(this.gameModel==1?Color.White:'#1a2020')
            .fontSize(18)
            .onClick(()=>{this.gameModel=1})

          Button('蓝牙对局')
            .width('100%')
            .backgroundColor(this.gameModel==2?'#a59f6':'#8bb1b1')
            .fontColor(this.gameModel==2?Color.White:'#1a2020')
            .fontSize(18)
            .onClick(()=>{this.gameModel=2})
        }
      }
      .width('240vp')
      .height('206vp')
      .padding({top:'10vp',bottom:'8vp',right:'20vp',left:'20vp'})
      .margin('10vp')
      .backgroundColor('#fff')
      .border({
        width:'1vp',
        color:'#e3bbbb',
        style:BorderStyle.Solid,
        radius:20
      })

      Column(){
        Text('游戏难度:')
          .fontSize(24)
          .fontWeight(500)
          .margin({bottom:'10vp'})

        Column({space:10}){
          Button('简单')
            .width('100%')
            .backgroundColor(this.gameEasy==0?'#a59f6':'#8bb1b1')
            .fontColor(this.gameEasy==0?Color.White:'#1a2020')
            .fontSize(18)
            .onClick(()=>{this.gameEasy=0})

          Button('普通')
            .width('100%')
            .backgroundColor(this.gameEasy==1?'#a59f6':'#8bb1b1')
            .fontColor(this.gameEasy==1?Color.White:'#1a2020')
            .fontSize(18)
            .onClick(()=>{this.gameEasy=1})

          Button('困难')
            .width('100%')
            .backgroundColor(this.gameEasy==2?'#a59f6':'#8bb1b1')
            .fontColor(this.gameEasy==2?Color.White:'#1a2020')
            .fontSize(18)
            .onClick(()=>{this.gameEasy=2})

          Button('非常难')
            .width('100%')
            .backgroundColor(this.gameEasy==3?'#a59f6':'#8bb1b1')
            .fontColor(this.gameEasy==3?Color.White:'#1a2020')
            .fontSize(18)
            .onClick(()=>{this.gameEasy=3})

        }
      }
      .width('240vp')
      .height('260vp')
      .padding({top:'10vp',bottom:'8vp',right:'20vp',left:'20vp'})
      .margin('30vp')
      .backgroundColor('#fff')
      .border({
        width:'1vp',
        color:'#e3bbbb',
        style:BorderStyle.Solid,
        radius:20
      })
      //
      Button('开始游戏')
        .fontSize(28)
        .width('180vp')
        .height('54vp')
        .onClick(()=>{
          if(this.gameModel===2){//蓝牙模式，暂不开启
            this.dialogController?.open()
            setTimeout(()=>{
              this.dialogController?.close()
            },2200)
          }else {
            this.pathStack.pushPathByName('game',{gameModel:this.gameModel,gameEasy:this.gameEasy,Id:this.Id,Name:this.Name} as gameItem , false)
          }
        })
    }
    .width('100%')
    .height('100%')
    .padding({top:'20vp',bottom:'15vp',left:'40vp',right:'40vp'})

  }

}