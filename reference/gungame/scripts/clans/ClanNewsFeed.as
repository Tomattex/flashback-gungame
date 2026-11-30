// Readable reference copy - original obfuscated name: §_-7V§.§_-97§
package clans
{
   import gameutils.Duration;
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
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2053")]
   public class ClanNewsFeed extends MovieClip
   {
      
      public static var wallMessageSpacing:Number = 6;
      
      public var cancelReplyButton:MenuButton;
      
      public var replyingToText:TextField;
      
      public var scrollbar:SimpleButton;
      
      public var newsmask:MovieClip;
      
      public var scrollbartrack:MovieClip;
      
      public var postMessageButton:MenuButton;
      
      public var cancelReplyLabel:TextField;
      
      public var wallMessageInput:TextField;
      
      private var wallMessageClips:Array;
      
      private var wallMessagesData:Array;
      
      private var wallMessagesContainer:MovieClip;
      
      private var scrollDragOffsetY:Number;
      
      private var replyToMessageID:Number = 0;
      
      private var lastValidInputText:String;
      
      public function ClanNewsFeed()
      {
         super();
         this.wallMessageClips = new Array();
         this.wallMessagesContainer = new MovieClip();
         addChild(this.wallMessagesContainer);
         this.wallMessagesContainer.y = -35;
         this.wallMessagesContainer.mask = this.newsmask;
         this.scrollbar.addEventListener(MouseEvent.MOUSE_DOWN,this.onScrollbarMouseDown);
         this.getMessages();
         this.postMessageButton.addEventListener(MouseEvent.CLICK,this.onPostMessageClicked);
         this.wallMessageInput.addEventListener(MouseEvent.CLICK,this.onWallInputClicked);
         this.scrollbartrack.visible = false;
         this.scrollbar.visible = false;
         this.wallMessageInput.addEventListener(Event.CHANGE,this.onLimitedTextChange);
         this.cancelReplyButton.visible = false;
         this.cancelReplyLabel.visible = false;
         this.cancelReplyButton.addEventListener(MouseEvent.CLICK,this.onCancelReplyClicked);
         tabEnabled = false;
         tabChildren = false;
      }
      
      private function onCancelReplyClicked(param1:MouseEvent) : *
      {
         this.replyingToText.text = "";
         this.replyToMessageID = 0;
         this.cancelReplyButton.visible = false;
         this.cancelReplyLabel.visible = false;
      }
      
      private function onLimitedTextChange(param1:Event) : *
      {
         if(this.wallMessageInput.textHeight > 250)
         {
            this.wallMessageInput.text = this.lastValidInputText;
         }
         else
         {
            this.lastValidInputText = this.wallMessageInput.text;
         }
      }
      
      private function onWallInputClicked(param1:MouseEvent) : *
      {
         if(this.wallMessageInput.text == "Leave a message on the clan wall by typing it here!\r")
         {
            this.wallMessageInput.text = "";
         }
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
         this.wallMessagesContainer.y = -35 - Math.max(this.wallMessagesContainer.height + 5 - this.newsmask.height,0) * _loc4_;
      }
      
      private function updateScrollContentPosition() : *
      {
         var _loc2_:* = 250 - this.scrollbar.height;
         var _loc3_:* = (this.scrollbar.y - -35) / (_loc2_ - -35);
         this.wallMessagesContainer.y = -35 - Math.max(this.wallMessagesContainer.height + 5 - this.newsmask.height,0) * _loc3_;
      }
      
      private function onScrollbarMouseUp(param1:MouseEvent) : *
      {
         stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onScrollbarDrag);
         stage.removeEventListener(MouseEvent.MOUSE_UP,this.onScrollbarMouseUp);
      }
      
      private function onPostMessageClicked(param1:MouseEvent) : *
      {
         if(this.wallMessageInput.text == "" || this.wallMessageInput.text == "Leave a message on the clan wall by typing it here!\r")
         {
            return;
         }
         this.postClanWallMessage(this.replyToMessageID,this.wallMessageInput.text);
         this.wallMessageInput.text = "";
         this.replyingToText.text = "";
         this.replyToMessageID = 0;
         this.cancelReplyButton.visible = false;
         this.cancelReplyLabel.visible = false;
      }
      
      private function clearMessages() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < this.wallMessageClips.length)
         {
            this.wallMessagesContainer.removeChild(this.wallMessageClips[_loc1_]);
            this.wallMessageClips[_loc1_] = null;
            _loc1_++;
         }
         this.wallMessageClips = new Array();
      }
      
      private function drawMessages(param1:Array, param2:Date) : *
      {
         var _loc5_:ClanWallMessage = null;
         this.wallMessagesData = param1;
         this.wallMessageClips = new Array();
         var _loc3_:Number = 0;
         var _loc4_:* = 0;
         while(_loc4_ < param1.length)
         {
            _loc5_ = new ClanWallMessage();
            _loc5_.toptext.text = param1[_loc4_].username + " (" + Duration.fromDates(param1[_loc4_].date,param2).readableDuration + " ago)";
            _loc5_.subTextField.text = param1[_loc4_].message;
            _loc5_.y = _loc3_;
            _loc5_.subTextField.autoSize = TextFieldAutoSize.LEFT;
            _loc5_.subTextField.wordWrap = true;
            _loc5_.bgPanel.height = 25 + _loc5_.subTextField.textHeight;
            _loc5_.username = param1[_loc4_].username;
            _loc5_.id = param1[_loc4_].id;
            _loc5_.replyButton.addEventListener(MouseEvent.CLICK,this.onReplyClicked);
            if(param1[_loc4_].isReply == true)
            {
               _loc5_.x = 20;
               _loc5_.bgPanel.width -= 20;
               _loc5_.toptext.width -= 20;
               _loc5_.subTextField.width -= 20;
               _loc5_.replyLabel.visible = false;
               _loc5_.replyButton.visible = false;
            }
            _loc3_ += _loc5_.height + wallMessageSpacing;
            this.wallMessagesContainer.addChild(_loc5_);
            this.wallMessageClips.push(_loc5_);
            _loc4_++;
         }
         if(this.wallMessagesContainer.height > this.newsmask.height)
         {
            this.scrollbartrack.visible = true;
            this.scrollbar.visible = true;
         }
         else
         {
            this.scrollbartrack.visible = false;
            this.scrollbar.visible = false;
         }
         this.updateScrollContentPosition();
      }
      
      private function onReplyClicked(param1:MouseEvent) : *
      {
         this.replyToMessageID = param1.target.parent.id;
         this.replyingToText.text = "Replying to " + param1.target.parent.username;
         this.cancelReplyButton.visible = true;
         this.cancelReplyLabel.visible = true;
         this.cancelReplyLabel.x = -247 + this.replyingToText.textWidth + 15;
         this.cancelReplyButton.x = -247 + this.replyingToText.textWidth + 15 + 25;
      }
      
      private function getMessages() : *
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
            var _loc2_:Array = null;
            var _loc3_:* = undefined;
            var _loc4_:Date = null;
            var _loc5_:Object = null;
            var _loc6_:Number = NaN;
            var _loc7_:* = undefined;
            if(param1.target.data["code"] != "success")
            {
               throw new Error("ERROR! PHP Didn\'t return success, instead returned: " + param1.target.data["code"]);
            }
            _loc2_ = new Array();
            _loc3_ = 0;
            while(_loc3_ < Number(param1.target.data["messagecount"]))
            {
               _loc5_ = new Object();
               _loc5_.username = param1.target.data["messageauthorname" + _loc3_];
               _loc5_.message = ChazTools.phpUnescape(param1.target.data["messagetext" + _loc3_]);
               _loc5_.id = param1.target.data["messageid" + _loc3_];
               _loc5_.date = Duration.stringToDate(param1.target.data["messagedatetime" + _loc3_]);
               if(param1.target.data["messagereplyto" + _loc3_] == "0")
               {
                  _loc5_.isReply = false;
                  _loc2_.push(_loc5_);
               }
               else
               {
                  _loc6_ = -1;
                  _loc7_ = 0;
                  while(_loc7_ < _loc2_.length)
                  {
                     if(_loc2_[_loc7_].id == param1.target.data["messagereplyto" + _loc3_])
                     {
                        _loc6_ = _loc7_;
                        break;
                     }
                     _loc7_++;
                  }
                  if(_loc6_ == -1)
                  {
                     throw new Error("source id not found!");
                  }
                  _loc5_.isReply = true;
                  _loc2_.splice(_loc6_ + 1,0,_loc5_);
               }
               _loc3_++;
            }
            _loc4_ = Duration.stringToDate(param1.target.data["now"]);
            drawMessages(_loc2_,_loc4_);
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 18;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.clanid = ClanScreen.myClanID;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
      
      private function postClanWallMessage(param1:Number, param2:String) : *
      {
         var randomShit:Number;
         var variables:URLVariables;
         var myLoader:URLLoader = null;
         var request:URLRequest = null;
         var handleLoaderError:Function = null;
         var onDataLoad:Function = null;
         var replyID:Number = param1;
         var message:String = param2;
         handleLoaderError = function(param1:IOErrorEvent):*
         {
            myLoader.load(request);
         };
         onDataLoad = function(param1:Event):*
         {
            if(param1.target.data["code"] != "success")
            {
               throw new Error("ERROR! PHP Didn\'t return success, instead returned: " + param1.target.data["code"]);
            }
            clearMessages();
            getMessages();
         };
         myLoader = new URLLoader();
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         randomShit = Math.floor(Math.random() * 100000) + 1;
         request = new URLRequest("http://www.multiplayer.gg/gungame/scripts/clans.php");
         request.method = URLRequestMethod.GET;
         variables = new URLVariables();
         variables.ignorethis = randomShit;
         variables.task = 19;
         variables.userid = GunGameMain.localPlayerAccount.playerStats.userID;
         variables.userpassword = GunGameMain.localPlayerAccount.password;
         variables.clanid = ClanScreen.myClanID;
         variables.clanreplyid = replyID;
         variables.clanmessage = message;
         request.data = variables;
         myLoader.dataFormat = URLLoaderDataFormat.VARIABLES;
         myLoader.load(request);
         myLoader.addEventListener(Event.COMPLETE,onDataLoad);
         myLoader.addEventListener(IOErrorEvent.IO_ERROR,handleLoaderError);
      }
   }
}

