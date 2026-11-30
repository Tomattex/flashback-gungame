// Readable reference copy - original obfuscated name: §_-7V§.§_-i1§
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2004")]
   public class XPContributionPanel extends MovieClip
   {
      
      public var label:TextField;
      
      public var xpShareRatioText:TextField;
      
      private var saveButton:OptionButton;
      
      public function XPContributionPanel()
      {
         super();
         this.xpShareRatioText.restrict = "0-9";
         this.xpShareRatioText.addEventListener(Event.CHANGE,this.onXPRatioTextChange);
         this.label.visible = false;
         this.saveButton = new OptionButton("green","Save",false);
         addChild(this.saveButton);
         this.saveButton.x = -41;
         this.saveButton.y = 80;
         this.saveButton.addEventListener(MouseEvent.CLICK,this.onSaveClicked);
      }
      
      public function update() : *
      {
         this.xpShareRatioText.text = String(GunGameMain.localPlayerAccount.playerStats.xpClanRatio * 100) + "%";
      }
      
      private function onSaveClicked(param1:MouseEvent) : *
      {
         var _loc2_:String = this.xpShareRatioText.text;
         _loc2_ = _loc2_.replace("%","");
         var _loc3_:Number = Number(_loc2_);
         this.sendServerRequest(_loc3_ / 100);
         this.label.visible = false;
      }
      
      private function sendServerRequest(param1:Number) : *
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         var ratio:Number = param1;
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
               GunGameMain.localPlayerAccount.playerStats.xpClanRatio = ratio;
            }
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 21;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.xpshareratio = ratio;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function onXPRatioTextChange(param1:Event) : *
      {
         var _loc2_:String = this.xpShareRatioText.text;
         _loc2_ = _loc2_.replace("%","");
         var _loc3_:Number = Number(_loc2_);
         if(_loc3_ > 100)
         {
            _loc3_ = 100;
            this.xpShareRatioText.text = String(_loc3_) + "%";
         }
         else
         {
            this.xpShareRatioText.text = _loc2_ + "%";
         }
      }
   }
}

