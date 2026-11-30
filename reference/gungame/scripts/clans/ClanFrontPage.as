// Readable reference copy - original obfuscated name: §_-7V§.§_-i§
package clans
{
   import emblems.EmblemData;
   import emblems.EmblemView;
   import mainmenu.CloseButton;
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2090")]
   public class ClanFrontPage extends MovieClip
   {
      
      public var highcommandlabel:TextField;
      
      public var leveltext:TextField;
      
      public var memberstext:TextField;
      
      public var highcommandtext:TextField;
      
      public var membercounttext:TextField;
      
      public var tagtext:TextField;
      
      public var nametext:TextField;
      
      public var foundertext:TextField;
      
      public var biotext:TextField;
      
      public var memberslabel:TextField;
      
      public var returnbutton:CloseButton;
      
      public var frontPageUnusedText:TextField;
      
      private var _clanID:Number;
      
      private var _emblem:EmblemView;
      
      private var _requestButton:OptionButton;
      
      private var _requestWindow:RequestInviteWindow;
      
      public function ClanFrontPage(param1:Number)
      {
         super();
         this._clanID = param1;
         this.sendServerRequest(param1);
         this.returnbutton.addEventListener(MouseEvent.CLICK,this.returnClicked);
         this._emblem = new EmblemView(new EmblemData());
         addChild(this._emblem);
         this._emblem.x = -150;
         this._emblem.y = -175;
         this._requestButton = new OptionButton("green","Request Invite",true);
         addChild(this._requestButton);
         this._requestButton.addEventListener(MouseEvent.CLICK,this.onRequestInviteClicked);
         this._requestButton.x = -75;
         this._requestButton.y = 206;
         if(param1 != ClanScreen.myClanID)
         {
            this._requestButton.visible = true;
         }
         else
         {
            this._requestButton.visible = false;
         }
         tabEnabled = false;
         tabChildren = false;
      }
      
      private function onRequestInviteClicked(param1:MouseEvent) : *
      {
         if(!this._requestWindow)
         {
            this.openRequestInviteWindow();
         }
      }
      
      private function openRequestInviteWindow() : *
      {
         var requestReturn:Function = null;
         var requestConfirm:Function = null;
         requestReturn = function(param1:Event):*
         {
            closeRequestWindow();
         };
         requestConfirm = function(param1:Event):*
         {
            askForInvite(_clanID,_requestWindow.requesttext.text);
            closeRequestWindow();
            _requestButton.text = "Request sent!";
            _requestButton.mouseEnabled = false;
         };
         this._requestWindow = new RequestInviteWindow();
         addChild(this._requestWindow);
         this._requestWindow.addEventListener("returnClicked",requestReturn);
         this._requestWindow.addEventListener("requestClicked",requestConfirm);
      }
      
      private function closeRequestWindow() : *
      {
         removeChild(this._requestWindow);
         this._requestWindow = null;
      }
      
      private function returnClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("returnClicked"));
      }
      
      private function sendServerRequest(param1:Number) : *
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         var clanID:Number = param1;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            myLoader.load(request);
         };
         onDataLoad = function(param1:Event):*
         {
            var _loc2_:* = undefined;
            if(param1.target.data["code"] != "success")
            {
               throw new Error("PHP Fail on get applications");
            }
            if(param1.target.data["code"] == "success")
            {
               nametext.text = ChazTools.phpUnescape(param1.target.data["clanname"]);
               tagtext.text = ChazTools.phpUnescape(param1.target.data["tag"]);
               leveltext.text = param1.target.data["level"];
               membercounttext.text = param1.target.data["membercount"];
               _emblem.updateEmblemData(ChazTools.databaseStringToEmblemData(param1.target.data["emblemdata"]));
               highcommandtext.text = "";
               memberstext.text = "";
               _loc2_ = 0;
               while(_loc2_ < Number(param1.target.data["membercount"]))
               {
                  if(param1.target.data["memberrank" + _loc2_] == 0)
                  {
                     memberstext.appendText(param1.target.data["membername" + _loc2_] + "\n");
                  }
                  else if(param1.target.data["memberrank" + _loc2_] == 1)
                  {
                     highcommandtext.appendText(param1.target.data["membername" + _loc2_] + "\n");
                  }
                  else
                  {
                     foundertext.appendText(param1.target.data["membername" + _loc2_]);
                  }
                  _loc2_++;
               }
               highcommandtext.autoSize = "left";
               memberslabel.y = highcommandtext.y + highcommandtext.textHeight + 3;
               memberstext.y = memberslabel.y + 28;
               biotext.text = ChazTools.phpUnescape(param1.target.data["bio"]);
            }
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 9;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.clanid = clanID;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function askForInvite(param1:Number, param2:String) : *
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         var clanID:Number = param1;
         var requestMessage:String = param2;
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
            }
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 2;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.clanid = clanID;
         variables.requestinvitemessage = requestMessage;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
   }
}

