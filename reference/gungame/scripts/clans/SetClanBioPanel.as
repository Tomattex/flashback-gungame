// Readable reference copy - original obfuscated name: §_-7V§.§_-jt§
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2025")]
   public class SetClanBioPanel extends MovieClip
   {
      
      public var label:TextField;
      
      public var biotext:TextField;
      
      private var saveButton:OptionButton;
      
      public function SetClanBioPanel()
      {
         super();
         this.saveButton = new OptionButton("green","Save",false);
         addChild(this.saveButton);
         this.saveButton.x = -41;
         this.saveButton.y = 140;
         this.saveButton.addEventListener(MouseEvent.CLICK,this.onSaveClicked);
         this.label.visible = false;
         this.biotext.text = ClanScreen.myClanBio;
      }
      
      private function onSaveClicked(param1:MouseEvent) : *
      {
         this.sendServerRequest(this.biotext.text);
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
         var bio:String = param1;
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
               label.visible = true;
               ClanScreen.myClanBio = bio;
            }
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 7;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.clanid = ClanScreen.myClanID;
         variables.clanbio = bio;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
   }
}

