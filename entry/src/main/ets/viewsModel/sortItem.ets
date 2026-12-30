import sortItemAble from './sortItemModel'
import { LengthMetrics } from '@kit.ArkUI';
import playerItem from "../viewsModel/playerItem"
import { transformLeaderboard,getPlayerRankInfo} from '../utils/common'

// 每个榜单在显示前生成一次，显示期间数据不变，无需发送变更通知。
class LeaderboardDataSource implements IDataSource {
  private readonly rows: sortItemAble[];

  constructor(rows: sortItemAble[]) {
    this.rows = rows;
  }

  totalCount(): number {
    return this.rows.length;
  }

  getData(index: number): sortItemAble {
    return this.rows[index];
  }

  registerDataChangeListener(_listener: DataChangeListener): void {}
  unregisterDataChangeListener(_listener: DataChangeListener): void {}
}

@Component
export default struct sortItemBuilder {

  @Link isCount:boolean;//是否是总数榜，否则是速度榜
  @Link speedMode:number; //0,1,2,3  简单，普通，困难，特难; -1 不是速度榜
  @Link showContent:playerItem[];  //请传来的数据
  //榜单内容 [{num:'一',ID:'张三',grade:'20'},{num:'二',ID:'张三',grade:'20'},{num:'三',ID:'张三',grade:'20'}]
  private content: LeaderboardDataSource = new LeaderboardDataSource([]);
  //个人成绩
  @State selfGrade:sortItemAble | null =null
  //数据持久化,应用ID
  @StorageLink('ID') Id: string ='';

  aboutToAppear(): void {
    //榜单内容
    this.content = new LeaderboardDataSource(transformLeaderboard(this.showContent,this.isCount,this.speedMode));
    //个人成绩
    this.selfGrade=getPlayerRankInfo(this.showContent,this.isCount,this.speedMode,this.Id)
  }

  @Builder
  tit(){
      if(this.isCount){
        Row(){
          Row(){
            Text('名次').fontSize(22).fontWeight(500).margin({right:'20vp'})
            Text('昵称').fontSize(22).fontWeight(500)
          }
          Text('过关题数').fontSize(22).fontWeight(500)
        }
        .backgroundColor('#fff')
        .justifyContent(FlexAlign.SpaceBetween)
        .width('100%')
        .height('48vp')
        .padding({top:'8vp',bottom:'5vp',right:'20vp',left:'15vp'})
        .border({
          width:{top:LengthMetrics.vp(1),bottom:LengthMetrics.vp(1),start:LengthMetrics.vp(1),end:LengthMetrics.vp(1)},
          color:'#e3bbbb',
          radius:{topStart:LengthMetrics.vp(20),topEnd:LengthMetrics.vp(20)}
        })
      }
      else {
        Row(){
          Row(){
            Text('名次').fontSize(22).fontWeight(500).margin({right:'20vp'})
            Text('昵称').fontSize(22).fontWeight(500)
          }
          Text('用时(分)').fontSize(22).fontWeight(500)
        }
        .backgroundColor('#fff')
        .justifyContent(FlexAlign.SpaceBetween)
        .width('100%')
        .height('10%')
        .padding({top:'8vp',bottom:'5vp',right:'20vp',left:'15vp'})
        .border({
          width:{top:LengthMetrics.vp(1),bottom:LengthMetrics.vp(1),start:LengthMetrics.vp(1),end:LengthMetrics.vp(1)},
          color:'#e3bbbb',
          radius:{topStart:LengthMetrics.vp(20),topEnd:LengthMetrics.vp(20)}
        })
      }

  }

  build() {
    Column(){
      this.tit()
      List(){
        //榜单
        LazyForEach(this.content,(item:sortItemAble)=>{
          ListItem(){
            Row(){
              Row(){
                Text(item.num).fontSize(26).fontWeight(500).margin({right:'50vp'}).fontColor(Color.Orange)
                Text(item.ID).fontStyle(FontStyle.Italic)
              }
              Text(item.grade).margin({right:15}) //成绩
            }
            .justifyContent(FlexAlign.SpaceBetween)
            .width('100%')
            .height('51vp')
            .padding({top:'5vp',bottom:'5vp',right:'20vp',left:'15vp'})
            .border({
              width:{bottom:'1vp'},
              color:{bottom:'#e3bbbb'},
              style:{bottom:BorderStyle.Solid}
            })
          }
        }, (_item: sortItemAble, index: number): string => index.toString())
      }
      .backgroundColor('#fff')
      .width('100%')
      .height('78%')
      .border({
        width:{top:LengthMetrics.vp(0),bottom:LengthMetrics.vp(0),start:LengthMetrics.vp(1),end:LengthMetrics.vp(1)},
        color:'#e3bbbb'
      })
      //个人成绩
      Row(){
        if(this.selfGrade){
          Row(){
            Text(this.selfGrade.num).fontSize(26).fontWeight(500).margin({right:'50vp'})
            Text('我'+'('+this.selfGrade.ID+')').fontWeight(500).fontSize(20)//*****
          }
          Text(this.selfGrade.grade).margin({right:15}) //成绩
        }else {
          Row(){
            Text('暂无成绩').fontSize(24)
          }.width("100%").justifyContent(FlexAlign.Center)
        }
      }
      .backgroundColor('#f9f9f9')
      .borderRadius('20vp')
      .justifyContent(FlexAlign.SpaceBetween)
      .width('100%')
      .height('10%')
      .padding({top:'5vp',bottom:'8vp',right:'20vp',left:'15vp'})
      .border({
        width:{top:LengthMetrics.vp(1),bottom:LengthMetrics.vp(1),start:LengthMetrics.vp(1),end:LengthMetrics.vp(1)},
        color:'#e3bbbb',
        radius:{bottomStart:LengthMetrics.vp(20),bottomEnd:LengthMetrics.vp(20)}
      })
      //
      Row(){}.height('2%')

    }
  }
}