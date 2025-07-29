import main from '../views/main'
import mine from '../views/mine'
import sort from '../views/sort'

// 跳转页面入口函数
@Builder
export function layoutBuilder() {
  layout();
}

@Component
struct layout {
  @State currentIndex: number = 0;//导航栏当前索引

  @State pathStack: NavPathStack = new NavPathStack();//能传送

  @Builder
  tabBuilder(title: string, targetIndex: number, selectedImg: Resource, normalImg: Resource) {
    Column() {
      Image(this.currentIndex === targetIndex ? selectedImg : normalImg)
        .size({ width: 25, height: 25 })
        .margin({bottom:5})
      Text(title)
        .fontColor(this.currentIndex === targetIndex ? '#1698CE' : '#6B6B6B')
    }
    .onClick(()=>{
      this.currentIndex=targetIndex
    })
    .width('100%')
    .height(50)
    .justifyContent(FlexAlign.Center)
  }

  build() {
    NavDestination() {
      Tabs({ barPosition: BarPosition.End , index: this.currentIndex }) {
        TabContent() {
          Column(){
            main({pathStack:this.pathStack})
          }
        }
        .backgroundColor('#F1F3F5')
        .tabBar(this.tabBuilder('首页',0,$r('app.media.home_selected'),$r('app.media.home_normal')))

        TabContent() {
          sort()
        }
        .backgroundColor('#F1F3F5')
        .tabBar(this.tabBuilder('排行榜',1,$r('app.media.discover_selected'),$r('app.media.discover_normal')))

        TabContent() {
          Column(){
            mine()
            Column(){
              Row(){
                Text('个人记录').fontSize(20)
                Image($r('app.media.arrow'))
                  .width(18)
                  .height(18)
              }
              .width('87%')
              .justifyContent(FlexAlign.SpaceBetween)
              .padding({top:'5vp',bottom:'5vp',right:'20vp',left:'15vp'})
              .backgroundColor('#ffffff')
              .borderRadius('10vp')
              .height('48vp')
              .onClick(()=>{
                this.pathStack.pushPathByName('record', null, false)
              })

            }
            .height('32%')
          }
        }
        .backgroundColor('#F1F3F5')
        .tabBar(this.tabBuilder('我的', 2, $r('app.media.mine_selected'), $r('app.media.mine_normal')))
      }
      .backgroundColor('#F1F3F5')
      .onSelected((index: number) => {
        this.currentIndex = index;
      })
    }
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack;
    })
  }
}