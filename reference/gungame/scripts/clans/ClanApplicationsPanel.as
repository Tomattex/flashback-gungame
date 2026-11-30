// Readable reference copy - original obfuscated name: §_-7V§.§_-ea§
package clans
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.MouseEvent;
   import flash.net.URLLoader;
   import flash.net.URLLoaderDataFormat;
   import flash.net.URLRequest;
   import flash.net.URLRequestMethod;
   import flash.net.URLVariables;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2045")]
   public class ClanApplicationsPanel extends MovieClip
   {
      
      public var scrollbar:SimpleButton;
      
      public var noapplicationstext:TextField;
      
      public var scrollbartrack:MovieClip;
      
      public var applicationsmask:MovieClip;
      
      public var applicationArray:Array = new Array();
      
      private var _applicationContainer:MovieClip;
      
      private var scrollDragOffsetY:Number;
      
      public function ClanApplicationsPanel()
      {
         super();
         this._applicationContainer = new MovieClip();
         addChild(this._applicationContainer);
         this._applicationContainer.mask = this.applicationsmask;
         this.scrollbar.addEventListener(MouseEvent.MOUSE_DOWN,this.onScrollbarMouseDown);
      }
      
      private function onScrollbarMouseDown(param1:MouseEvent) : *
      {
         stage.addEventListener(MouseEvent.MOUSE_MOVE,this.onScrollbarDrag);
         stage.addEventListener(MouseEvent.MOUSE_UP,this.onScrollbarMouseUp);
         this.scrollDragOffsetY = param1.localY;
      }
      
      private function onScrollbarDrag(param1:MouseEvent) : *
      {
         this.scrollbar.y = this.mouseY - this.scrollDragOffsetY;
         var _loc3_:* = 250 - this.scrollbar.height;
         this.scrollbar.y = Math.max(this.scrollbar.y,-35);
         this.scrollbar.y = Math.min(this.scrollbar.y,_loc3_);
         var _loc4_:* = (this.scrollbar.y - -35) / (_loc3_ - -35);
         this._applicationContainer.y = -Math.max(this._applicationContainer.height + 5 - this.applicationsmask.height,0) * _loc4_;
      }
      
      private function updateScrollContentPosition() : *
      {
         var _loc2_:* = 250 - this.scrollbar.height;
         var _loc3_:* = (this.scrollbar.y - -35) / (_loc2_ - -35);
         this._applicationContainer.y = -Math.max(this._applicationContainer.height + 5 - this.applicationsmask.height,0) * _loc3_;
      }
      
      private function onScrollbarMouseUp(param1:MouseEvent) : *
      {
         stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onScrollbarDrag);
         stage.removeEventListener(MouseEvent.MOUSE_UP,this.onScrollbarMouseUp);
      }
      
      public function update() : *
      {
         this.noapplicationstext.visible = false;
         this.clearApplicationRows();
         this.loadClanApplications();
      }
      
      private function clearApplicationRows() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < this.applicationArray.length)
         {
            this._applicationContainer.removeChild(this.applicationArray[_loc1_]);
            this.applicationArray[_loc1_] = null;
            _loc1_++;
         }
         this.applicationArray = null;
      }
      
      private function loadClanApplications() : *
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
            var _loc2_:Number = NaN;
            var _loc3_:Number = NaN;
            var _loc4_:* = undefined;
            var _loc5_:ClanApplicationRow = null;
            var _loc6_:String = null;
            if(param1.target.data["code"] != "success")
            {
               throw new Error("PHP Fail on get applications");
            }
            if(param1.target.data["code"] == "success")
            {
               _loc2_ = Number(param1.target.data["cant"]);
               applicationArray = new Array();
               _loc3_ = 0;
               _loc4_ = 0;
               while(_loc4_ < _loc2_)
               {
                  _loc5_ = new ClanApplicationRow();
                  _loc6_ = unescape(param1.target.data["message" + _loc4_]).split("\\r").join("\r");
                  _loc6_ = _loc6_.split("\\\'").join("\'");
                  _loc5_.targetUserID = param1.target.data["userid" + _loc4_];
                  _loc5_.applicantUserName = param1.target.data["username" + _loc4_];
                  _loc5_.username.text = param1.target.data["username" + _loc4_] + " (Lv" + param1.target.data["level" + _loc4_] + ")";
                  _loc5_.message.text = _loc6_;
                  _loc5_.message.autoSize = TextFieldAutoSize.LEFT;
                  _loc5_.message.wordWrap = true;
                  _loc5_.bgPanel.height = Math.max(35 + _loc5_.message.textHeight,65);
                  _applicationContainer.addChild(_loc5_);
                  _loc5_.y = _loc3_;
                  _loc5_.addEventListener("updateAfterServerRequest",updateAfterServerRequest);
                  _loc3_ += _loc5_.height + 10;
                  applicationArray.push(_loc5_);
                  _loc4_++;
               }
               if(_loc2_ > 0)
               {
                  noapplicationstext.visible = false;
               }
               else
               {
                  noapplicationstext.visible = true;
               }
               if(_applicationContainer.height > applicationsmask.height)
               {
                  scrollbartrack.visible = true;
                  scrollbar.visible = true;
               }
               else
               {
                  scrollbartrack.visible = false;
                  scrollbar.visible = false;
               }
            }
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 11;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.clanid = ClanScreen.myClanID;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function updateAfterServerRequest(param1:Event) : *
      {
         this.update();
      }
   }
}

