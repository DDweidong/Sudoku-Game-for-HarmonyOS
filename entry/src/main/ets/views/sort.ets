import sortItemBuilder from '../viewsModel/sortItem'
import { playersHttpUtils } from "../utils/network/playersHttpUtils";
import playerItem from "../viewsModel/playerItem"

@Builder
export default  function sortBuilder() {
  sort();
}

@Component
struct sort {
  @State currentIndex: number = 0;//导航栏当前索引
  @State inCurrentIndex: number = 0;//速度榜当前索引
  //传递的值
  @State isCount:boolean=true
  @State isSpeed:boolean=false
  //
  @State countM:number=-1
  @State easyM:number=0
  @State commonM:number=1
  @State diffM:number=2
  @State hardM:number=3
  //请求的数据  [
  //     {
  //       "id": "102268b3-1388-4370-b393-7780ee977443",
  //       "name": "拉S",
  //       "count": 9,
  //       "easy": 3,
  //       "common": 12345,
  //       "difficult": 14,
  //       "hard": 12345,
  //       "tot": 9
  //     },
  //     {
  //       "id": "24d7eb05-fc6c-4458-aa20-f2d6b0bec340",
  //       "name": "一",
  //       "count": 4,
  //       "easy": 1,
  //       "common": 12345,
  //       "difficult": 2,
  //       "hard": 12345,
  //       "tot": 5
  //     },
  //     {
  //       "id": "3008b684-b9a9-49a5-8cbf-5b982ed80d81",
  //       "name": "点",
  //       "count": 12,
  //       "easy": 2,
  //       "common": 5,
  //       "difficult": 3,
  //       "hard": 12345,
  //       "tot": 13
  //     },
  //     {
  //       "id": "e8c93cfe-be7c-4a40-91d9-93442734cec2",
  //       "name": "东",
  //       "count": 12,
  //       "easy": 12345,
  //       "common": 8,
  //       "difficult": 1,
  //       "hard": 15,
  //       "tot": 16
  //     }
  //   ]
  @State content:playerItem[]=[]
  @State isShow:boolean=false

  //自定义导航栏
  @Builder
  tabBuilder(tit:string, targetIndex: number){
      Text(tit)
        .fontSize(18)
        .backgroundColor(this.currentIndex === targetIndex ? '#fff':'#F1F3F5')
        .padding({top:'6vp',bottom:'6vp',right:'12vp',left:'12vp'})
        .borderRadius('15vp')
        .onClick(()=>{
          this.currentIndex=targetIndex
        })
  }
  //速度榜导航栏
  @Builder
  inTabBuilder(tit:string,targetIndex: number){
    Text(tit)
      .padding({top:'0vp',bottom:'8vp'})
      .fontSize(18)
      .fontColor(this.inCurrentIndex== targetIndex ? '#355DC9':'#677273')
      .onClick(()=>{
        this.inCurrentIndex=targetIndex
      })
  }

  //请求数据
  async aboutToAppear(): Promise<void> {
    let PlayerUtil:playersHttpUtils=new playersHttpUtils()
    await PlayerUtil.getHttpRequest().then((value:Array<playerItem>)=>{
      this.content=value
      this.isShow=true
    })

  }


  build() {

    Tabs({barPosition:BarPosition.Start,index: this.currentIndex}){
      TabContent(){
          if(this.isShow){
            sortItemBuilder({isCount:this.isCount,speedMode:this.countM,showContent:this.content})
          }else {
            Row() {
              Text('等待服务器响应...').fontSize(30).fontWeight(600)
            }
            .justifyContent(FlexAlign.Center)
            .height(100)
          }
      }
      .padding({top:'0vp',bottom:'20vp',left:'33vp',right:'33vp'})
      .tabBar(this.tabBuilder('总数榜',0))

      TabContent(){
        Tabs({barPosition:BarPosition.Start,index:this.inCurrentIndex}){
          TabContent(){
            sortItemBuilder({isCount:this.isSpeed,speedMode:this.easyM,showContent:this.content})
          }
          .margin({top:'8vp'})
          .tabBar(this.inTabBuilder('简单榜',0))

          TabContent(){
            sortItemBuilder({isCount:this.isSpeed,speedMode:this.commonM,showContent:this.content})
          }
          .margin({top:'8vp'})
          .tabBar(this.inTabBuilder('普通榜',1))

          TabContent(){
            sortItemBuilder({isCount:this.isSpeed,speedMode:this.diffM,showContent:this.content})
          }
          .margin({top:'8vp'})
          .tabBar(this.inTabBuilder('困难榜',2))

          TabContent(){
            sortItemBuilder({isCount:this.isSpeed,speedMode:this.hardM,showContent:this.content})
          }
          .margin({top:'8vp'})
          .tabBar(this.inTabBuilder('特难榜',3))
        }
        .barHeight('26vp')
        .onSelected((index: number) => {
          this.inCurrentIndex= index;
        })

      }
      .padding({top:'2vp',bottom:'20vp',left:'33vp',right:'33vp'})
      .tabBar(this.tabBuilder('速度榜',1))
    }
    .barWidth('160vp')
    .padding('10vp')
    .onSelected((index: number) => {
      this.currentIndex = index;
    })
  }
}