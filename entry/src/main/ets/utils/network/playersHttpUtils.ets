import { http } from "@kit.NetworkKit";
import playerItem from  "../../viewsModel/playerItem"

export class playersHttpUtils {
  httpRequest: http.HttpRequest;

  constructor() {
    this.httpRequest = http.createHttp();
  }

  //请求所有用户的信息
  async getHttpRequest() :Promise<playerItem[]>{
    let responseData: Array<playerItem> = [];
    await this.httpRequest.request("http://10.0.2.2:8080/game/players", { method: http.RequestMethod.GET,readTimeout:3000 })
      .then((data: http.HttpResponse) => {
        console.info('Result:' + data.result);
        console.info('code:' + data.responseCode);
        //
        responseData = JSON.parse(data.result as string)
      })
      return responseData
  }

  //根据ID来查询信息
  async getByIdHttpRequest(id:string) :Promise<playerItem>{
    let responseData: playerItem={id:'',name:'',easy:0,difficult:0,common:0,count:0,hard:0,tot:0};
    await this.httpRequest.request("http://10.0.2.2:8080/game/players/"+id, { method: http.RequestMethod.GET,readTimeout:3000 })
      .then((data: http.HttpResponse) => {
        console.info('Result:' + data.result);
        console.info('code:' + data.responseCode);
        //
        responseData = JSON.parse(data.result as string)
      })
    return responseData
  }


  //新增用户
  async setByIdHttpRequest( name:string,id:string) :Promise<string>{
    let responseData:string='';
    await this.httpRequest.request("http://10.0.2.2:8080/game/players/"+name+'/'+id, { method: http.RequestMethod.GET,readTimeout:2000 })
      .then((data: http.HttpResponse) => {
        console.info('Result:' + data.result);
        console.info('code:' + data.responseCode);
      })
    return responseData
  }

}