// Readable reference copy - original obfuscated name: §_-7V§.§_-lv§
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2018")]
   public class LeaveClanPanel extends MovieClip
   {
      
      public var leavebutton:MenuButton;
      
      public var leaveConfirmText:TextField;
      
      public function LeaveClanPanel()
      {
         super();
         this.leavebutton.addEventListener(MouseEvent.CLICK,this.onLeaveClanClicked);
      }
      
      private function onLeaveClanClicked(param1:MouseEvent) : *
      {
         if(this.leaveConfirmText.text == "leave" || this.leaveConfirmText.text == "\"leave\"")
         {
            this.leaveClan();
            this.leavebutton.visible = false;
         }
      }
      
      private function leaveClan() : *
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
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
               dispatchEvent(new Event("quitClan",true));
            }
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 5;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.userleavingclanid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.clanid = ClanScreen.myClanID;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
   }
}

