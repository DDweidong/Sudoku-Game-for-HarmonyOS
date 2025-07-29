import { playersHttpUtils } from "../utils/network/playersHttpUtils";
import playerItem from "../viewsModel/playerItem"

// 跳转页面入口函数
@Builder
export function recordBuilder() {
  record();
}

@Component
struct record {
  pathStack: NavPathStack = new NavPathStack();
  //
  @State easyMode:number|string="暂无"//简单模式
  @State commonMode:number|string="暂无" //普通模式
  @State diffMode:number|string="暂无" //困难模式
  @State hardMode:number|string="暂无"//特难模式
  @State content:playerItem={id:'',name:'',easy:0,difficult:0,common:0,count:0,hard:0,tot:0} //请求的数据
  //数据持久化,应用ID
  @StorageLink('ID') Id: string ='';

  //请求数据
  async aboutToAppear(): Promise<void> {
    let PlayerUtil:playersHttpUtils=new playersHttpUtils()
    await PlayerUtil.getByIdHttpRequest(this.Id).then((value:playerItem)=>{
      this.content=value
      //赋值，渲染
      if(this.content.easy!=12345){ this.easyMode=this.content.easy }
      if(this.content.common!=12345){ this.commonMode=this.content.common }
      if(this.content.difficult!=12345){ this.diffMode=this.content.difficult }
      if(this.content.hard!=12345){ this.hardMode=this.content.hard }

    })

  }

  build() {
    NavDestination() {
      Column(){
        List({ space: 18 }) {
          ListItem() {
            Row() {
              Text('简单模式：').fontSize(22)
              Text(typeof this.easyMode==='number'? this.easyMode+'分完赛':this.easyMode).fontSize(20)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .padding({
            top: '5vp',
            bottom: '5vp',
            right: '20vp',
            left: '15vp'
          })
          .width('100%')
          .height('48vp')

          ListItem() {
            Row() {
              Text('普通模式：').fontSize(22)
              Text(typeof this.commonMode==='number'? this.commonMode+'分完赛':this.commonMode).fontSize(20)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .padding({
            top: '5vp',
            bottom: '5vp',
            right: '20vp',
            left: '15vp'
          })
          .width('100%')
          .height('48vp')

          ListItem() {
            Row() {
              Text('困难模式：').fontSize(22)
              Text(typeof this.diffMode==='number'? this.diffMode+'分完赛':this.diffMode).fontSize(20)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .padding({
            top: '5vp',
            bottom: '5vp',
            right: '20vp',
            left: '15vp'
          })
          .width('100%')
          .height('48vp')

          ListItem() {
            Row() {
              Text('特难模式：').fontSize(22)
              Text(typeof this.hardMode==='number'? this.hardMode+'分完赛':this.hardMode).fontSize(20)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .padding({
            top: '5vp',
            bottom: '5vp',
            right: '20vp',
            left: '15vp'
          })
          .width('100%')
          .height('48vp')
        }
        .padding({top:'10vp',bottom:'10vp',right:'20vp',left:'20vp'})

      }
    }
    .title('个人最好记录')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}