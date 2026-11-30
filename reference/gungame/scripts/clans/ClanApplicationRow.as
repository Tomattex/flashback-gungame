// Readable reference copy - original obfuscated name: §_-7V§.§_-IN§
package clans
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.MouseEvent;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.net.URLVariables;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1991")]
   public class ClanApplicationRow extends MovieClip
   {
      
      public var declineApplicationButton:MenuButton;
      
      public var username:TextField;
      
      public var message:TextField;
      
      public var acceptApplicationButton:MenuButton;
      
      public var bgPanel:MovieClip;
      
      public var targetUserID:Number;
      
      public var applicantUserName:String;
      
      public function ClanApplicationRow()
      {
         super();
         this.acceptApplicationButton.addEventListener(MouseEvent.CLICK,this.onAcceptApplicationClicked);
         this.declineApplicationButton.addEventListener(MouseEvent.CLICK,this.onDeclineApplicationClicked);
      }
      
      private function onAcceptApplicationClicked(param1:MouseEvent) : *
      {
         this.sendServerRequest(true);
      }
      
      private function onDeclineApplicationClicked(param1:MouseEvent) : *
      {
         this.sendServerRequest(false);
      }
      
      private function sendServerRequest(param1:Boolean) : *
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         var accept:Boolean = param1;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            myLoader.load(request);
         };
         onDataLoad = function(param1:Event):*
         {
            if(param1.target.data["code"] != "success")
            {
               throw new Error("PHP Fail on get applications");
            }
            if(param1.target.data["code"] == "success")
            {
               dispatchEvent(new Event("updateAfterServerRequest"));
            }
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         if(accept)
         {
            variables.task = 3;
            variables.invitename = this.applicantUserName;
         }
         else
         {
            variables.task = 16;
            variables.useridofrequest = this.targetUserID;
         }
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.clanid = ClanScreen.myClanID;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
   }
}

