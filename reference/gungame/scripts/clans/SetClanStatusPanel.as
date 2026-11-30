// Readable reference copy - original obfuscated name: §_-7V§.§_-Oa§
package clans
{
   import dialogs.OptionButton;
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2012")]
   public class SetClanStatusPanel extends MovieClip
   {
      
      public var label:TextField;
      
      public var statustext:TextField;
      
      private var saveButton:OptionButton;
      
      public function SetClanStatusPanel()
      {
         super();
         this.saveButton = new OptionButton("green","Save",false);
         addChild(this.saveButton);
         this.saveButton.x = -42;
         this.saveButton.y = 42;
         this.saveButton.addEventListener(MouseEvent.CLICK,this.onSaveClicked);
         this.label.visible = false;
      }
      
      private function onSaveClicked(param1:MouseEvent) : *
      {
         this.sendServerRequest(this.statustext.text);
         this.label.visible = false;
      }
      
      private function sendServerRequest(param1:String) : *
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         var status:String = param1;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            myLoader.load(request);
         };
         onDataLoad = function(param1:Event):*
         {
            var _loc2_:MyClanScreen = null;
            if(param1.target.data["code"] != "success")
            {
               throw new Error("PHP Fail on get applications");
            }
            if(param1.target.data["code"] == "success")
            {
               label.visible = true;
               ClanScreen.myClanStatus = status;
               _loc2_ = parent as MyClanScreen;
               _loc2_.clanstatus.text = status;
            }
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 6;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.clanid = ClanScreen.myClanID;
         variables.clanstatus = status;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
   }
}

