import { http } from "@kit.NetworkKit";
import {ResultModel} from '../../viewsModel/ResultModel'

export class gameHttpUtils {
  httpRequest: http.HttpRequest;

  constructor() {
    this.httpRequest = http.createHttp();
  }

  //根据模式，请求游戏，及答案
  async getGameRequest(mode:number) :Promise<ResultModel>{
    let responseData: ResultModel = {puzzle:[],solution:[]};
    await this.httpRequest.request("http://10.0.2.2:8080/game/mode/"+mode.toString(), { method: http.RequestMethod.GET,readTimeout:2000 })
      .then((data: http.HttpResponse) => {
        console.info('Result:' + data.result);
        console.info('code:' + data.responseCode);
        //
        responseData = JSON.parse(data.result as string)
      })
    return responseData
  }


  //单人模式下，根据ID，存数据库
  async setHttpRequest( mode:number,id:string,grade:number) :Promise<string>{
    let responseData:string='';
    await this.httpRequest.request("http://10.0.2.2:8080/game/"+mode.toString()+'/'+grade.toString()+'/'+id, { method: http.RequestMethod.GET,readTimeout:2000 })
      .then((data: http.HttpResponse) => {
        console.info('Result:' + data.result);
        console.info('code:' + data.responseCode);
      })
    return responseData
  }

}