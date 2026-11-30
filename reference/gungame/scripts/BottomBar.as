// Readable reference copy - original obfuscated name: §_-Uj§
package
{
   import togglebuttons.RoomToggleButton;
   import caurina_transitions.Tweener;
   import adobe_serialization_json.JSON;
   import events.*;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.FocusEvent;
   import flash.events.IOErrorEvent;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.media.Sound;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.clearInterval;
   import flash.utils.setInterval;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2217")]
   public class BottomBar extends MovieClip
   {
      
      public static var youtubeApiKey:String = "AIzaSyDMjbubuacj-yczho7gu36xreJamsDP6vQ";
      
      public static var $nameTextColor:String = "#beecd7";
      
      public static var messageTextColor:String = "#c1d9ec";
      
      public var songTitleText:TextField;
      
      public var volumeKnob:SimpleButton;
      
      public var noSongOverlay:MovieClip;
      
      public var inputtext:TextField;
      
      public var helptext:TextField;
      
      public var maintext:TextField;
      
      public var joinbutton:SimpleButton;
      
      public var jukeboxLoopButton:SimpleButton;
      
      public var jukeboxprevbutton:SimpleButton;
      
      public var jukeboxNextButton:SimpleButton;
      
      public var fpsText:TextField;
      
      public var jukeboxStopButton:SimpleButton;
      
      public var songTimeText:TextField;
      
      private var jukeboxPlayer:YouTubeJukeboxPlayer;
      
      private var songTimeInterval:*;
      
      private var volumeDragStartX:Number;
      
      private var volumeDragStartVolume:Number;
      
      private var _jukeBoxVolumeTravelDistance:Number = 150;
      
      private var volumeKnobMinX:Number = 735;
      
      private var volumeKnobMaxX:Number = 830;
      
      private var volumeDragOffsetX:Number;
      
      private var roomSettingsLockedFlag:Boolean = false;
      
      public var modeToggle:RoomToggleButton;
      
      public var editToggle:RoomToggleButton;
      
      public var pvpToggle:RoomToggleButton;
      
      public var terrainDamageToggle:RoomToggleButton;
      
      public function BottomBar(param1:Boolean)
      {
         super();
         this.tabChildren = false;
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.modeToggle = new RoomToggleButton("Loading");
         addChild(this.modeToggle);
         this.modeToggle.y = -1;
         this.editToggle = new RoomToggleButton("Edit On");
         addChild(this.editToggle);
         this.editToggle.y = 24;
         this.pvpToggle = new RoomToggleButton("PVP On - FFA");
         addChild(this.pvpToggle);
         this.pvpToggle.y = 49;
         this.terrainDamageToggle = new RoomToggleButton("Terrain Dmg On");
         addChild(this.terrainDamageToggle);
         this.terrainDamageToggle.y = 74;
         this.modeToggle.x = this.editToggle.x = this.pvpToggle.x = this.terrainDamageToggle.x = 9;
         this.jukeboxPlayer = new YouTubeJukeboxPlayer();
         this.jukeboxPlayer.addEventListener(VideoTitleEvent.GOT_TITLE,this.onSongTitleReceived);
         this.inputtext.addEventListener(FocusEvent.FOCUS_IN,this.onChatInputFocusChanged);
         this.inputtext.addEventListener(FocusEvent.FOCUS_OUT,this.onChatInputFocusChanged);
         this.joinbutton.addEventListener(MouseEvent.CLICK,this.onMainMenuButtonClicked);
         this.joinbutton.addEventListener(MouseEvent.ROLL_OVER,this.onMainMenuButtonRollOver);
         this.songTimeInterval = setInterval(this.updateSongTimeText,1000);
         this.volumeKnob.addEventListener(MouseEvent.MOUSE_DOWN,this.onVolumeKnobMouseDown);
         StageSize.addEventListener("stageResized",this.onStageResized);
         this.volumeKnob.x = this.volumeKnobMinX + (this.volumeKnobMaxX - this.volumeKnobMinX) * 0.7;
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.bold = true;
         this.maintext.setTextFormat(_loc2_);
         this.inputtext.addEventListener(Event.CHANGE,this.onChatInputChanged);
         FpsCounter.addEventListener(FpsEvent.NEW_FPS_VALUE,this.onFpsUpdate);
         this.joinbutton.alpha = 0;
         this.helptext.text = "Press " + ChazTools.keyStringFromKeyCode(Settings.$chatKey).toLowerCase() + " to chat, enter to send";
         this.jukeboxPlayer.addEventListener("startedPlaying",this.onJukeboxPlayStateChanged);
         this.jukeboxPlayer.addEventListener("finishedPlaying",this.onJukeboxPlayStateChanged);
         if(param1)
         {
            this.pvpToggle.button.addEventListener(MouseEvent.CLICK,this.onPvpToggleClicked);
            this.editToggle.button.addEventListener(MouseEvent.CLICK,this.onEditToggleClicked);
            this.terrainDamageToggle.button.addEventListener(MouseEvent.CLICK,this.onTerrainToggleClicked);
            this.modeToggle.button.addEventListener(MouseEvent.CLICK,this.onModeToggleClicked);
            this.jukeboxprevbutton.addEventListener(MouseEvent.CLICK,this.onJukeboxPrevNextClicked);
            this.jukeboxNextButton.addEventListener(MouseEvent.CLICK,this.onJukeboxPrevNextClicked);
            this.jukeboxLoopButton.addEventListener(MouseEvent.CLICK,this.onJukeboxLoopClicked);
            this.jukeboxStopButton.addEventListener(MouseEvent.CLICK,this.onJukeboxStopClicked);
            this.maintext.addEventListener(TextEvent.LINK,this.onChatLinkClicked);
         }
         else
         {
            this.modeToggle.mouseEnabled = false;
            this.modeToggle.enabled = false;
            this.pvpToggle.mouseEnabled = false;
            this.pvpToggle.enabled = false;
            this.editToggle.mouseEnabled = false;
            this.editToggle.enabled = false;
            this.terrainDamageToggle.mouseEnabled = false;
            this.terrainDamageToggle.enabled = false;
            this.jukeboxprevbutton.mouseEnabled = false;
            this.jukeboxNextButton.mouseEnabled = false;
            this.jukeboxLoopButton.mouseEnabled = false;
            this.jukeboxStopButton.mouseEnabled = false;
            this.jukeboxprevbutton.visible = false;
            this.jukeboxNextButton.visible = false;
            this.jukeboxLoopButton.visible = false;
            this.jukeboxStopButton.visible = false;
         }
      }
      
      public static function extractYouTubeID(param1:String) : String
      {
         var _loc2_:RegExp = /watch(?:\/|(?:\?|.*&)v=)([^&][^&][^&][^&][^&][^&][^&][^&][^&][^&][^&])/ig;
         var _loc3_:Object = _loc2_.exec(param1);
         if(Boolean(_loc3_) && Boolean(_loc3_[1]))
         {
            return _loc3_[1];
         }
         return "null";
      }
      
      private function onJukeboxPlayStateChanged(param1:Event) : *
      {
         if(param1.type == "startedPlaying")
         {
            Tweener.addTween(this.noSongOverlay,{
               "alpha":0,
               "time":0.5,
               "transition":"linear"
            });
         }
         else
         {
            Tweener.addTween(this.noSongOverlay,{
               "alpha":1,
               "time":0.5,
               "transition":"linear"
            });
         }
      }
      
      public function showMainMenuButton() : *
      {
         Tweener.addTween(this.joinbutton,{
            "alpha":1,
            "time":0.2,
            "transition":"easeInOutSine"
         });
      }
      
      private function onFpsUpdate(param1:FpsEvent) : *
      {
         if(Settings.showFps)
         {
            this.fpsText.text = String(Math.ceil(param1.fps)) + "fps";
         }
         else
         {
            this.fpsText.text = "";
         }
      }
      
      private function onChatInputChanged(param1:Event) : *
      {
         SoundManager.playSound(subtleClick1);
      }
      
      private function onStageResized(param1:Event) : *
      {
         this.y = StageSize.playAreaHeight;
      }
      
      private function onMainMenuButtonClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("bottomMainMenuClicked",true));
         GunGameMain.statTracker.trackMilestone("Main menu clicked");
         SoundManager.playSound(click1);
      }
      
      private function onMainMenuButtonRollOver(param1:MouseEvent) : *
      {
         SoundManager.playSound(menumouseover1);
      }
      
      private function onChatInputFocusChanged(param1:FocusEvent) : *
      {
         if(param1.type == FocusEvent.FOCUS_IN)
         {
            this.helptext.visible = false;
         }
         if(param1.type == FocusEvent.FOCUS_OUT)
         {
            this.helptext.visible = true;
         }
      }
      
      private function onAddedToStage(param1:Event) : *
      {
         removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         stage.addEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp);
      }
      
      private function onStageKeyUp(param1:KeyboardEvent) : *
      {
         var _loc2_:Number = NaN;
         var _loc3_:TextField = null;
         if(param1.keyCode != Settings.$tabKey)
         {
            if(param1.keyCode == 13 && stage.focus == this.inputtext)
            {
               this.submitChatInput();
            }
            else if(param1.keyCode == Settings.$chatKey)
            {
               if(stage.focus is TextField)
               {
                  _loc3_ = stage.focus as TextField;
                  _loc2_ = _loc3_.backgroundColor;
               }
               if(!stage.focus || stage.focus.name != "signposttext" && _loc2_ != 4934475)
               {
                  this.toggleChatFocus();
               }
            }
         }
      }
      
      private function toggleChatFocus() : *
      {
         if(stage.focus != this.inputtext)
         {
            stage.focus = this.inputtext;
         }
         else
         {
            stage.focus = GunGameMain.focusTool;
         }
      }
      
      private function submitChatInput() : *
      {
         if(this.inputtext.text)
         {
            this.sendChatMessage();
         }
         stage.focus = GunGameMain.focusTool;
      }
      
      public function sendChatMessage() : *
      {
         var _loc1_:String = this.inputtext.text;
         this.inputtext.text = "";
         if(this.isChatCommand(_loc1_) == true)
         {
            GameSession.chatCommands.command(_loc1_);
         }
         else if(GameSession.localPlayerIndex == 0)
         {
            this.hostProcessChatMessage(GameSession.localPlayerIndex,_loc1_);
         }
         else
         {
            GameSession.networkEngine.sendStream.send("recvHostProcessChatMessage",GameSession.localPlayerIndex,_loc1_);
         }
      }
      
      private function isChatCommand(param1:String) : Boolean
      {
         if(param1.charAt(0) == "/")
         {
            return true;
         }
         return false;
      }
      
      public function showLevelThemeSong(param1:String) : *
      {
         var handleIOError:Function = null;
         var loadJSON:Function = null;
         var loader:URLLoader = null;
         var id:String = param1;
         handleIOError = function(param1:IOErrorEvent):*
         {
         };
         loadJSON = function(param1:Event):*
         {
            var _loc5_:String = null;
            var _loc2_:Object = JSON.decode(param1.target.data);
            var _loc3_:String = _loc2_.items[0].snippet.title;
            var _loc4_:String = _loc3_.substr(0,50);
            if(_loc3_.length > 50)
            {
               _loc4_ += "...";
            }
            if(GameSession.localPlayerIndex == 0)
            {
               _loc5_ = "(<u><a href=\"event:P" + id + "\">Play</a></u>) (<u><a href=\"event:C" + id + "\">Cue</a></u>)";
            }
            else
            {
               _loc5_ = "";
            }
            var _loc6_:String = "<font color=\'" + $nameTextColor + "\'><B>Level theme: </font>" + _loc4_ + "</i>" + _loc5_ + "</B>";
            maintext.htmlText += _loc6_ + "\n";
            maintext.scrollV = maintext.numLines - 1;
         };
         if(id != "null")
         {
            loader = new URLLoader();
            loader.addEventListener(Event.COMPLETE,loadJSON);
            loader.addEventListener(IOErrorEvent.IO_ERROR,handleIOError);
            loader.load(new URLRequest("https://www.googleapis.com/youtube/v3/videos?part=snippet&id=" + id + "&key=" + youtubeApiKey));
         }
      }
      
      public function hostProcessChatMessage(param1:Number, param2:String) : *
      {
         var loadJSON:Function;
         var jukeBoxSearchResult:String = null;
         var loader:URLLoader = null;
         var id:Number = param1;
         var message:String = param2;
         jukeBoxSearchResult = extractYouTubeID(message);
         if(jukeBoxSearchResult != "null")
         {
            loadJSON = function(param1:Event):*
            {
               var _loc6_:Sound = null;
               var _loc2_:Object = JSON.decode(param1.target.data);
               var _loc3_:String = _loc2_.items[0].snippet.title;
               var _loc4_:String = _loc3_.substr(0,50);
               if(_loc3_.length > 50)
               {
                  _loc4_ += "...";
               }
               var _loc5_:String = "<font color=\'" + $nameTextColor + "\'><B>&lt;" + GameSession.players[id].userName + "&gt;</font> " + _loc4_ + "</i> (<u><a href=\"event:P" + jukeBoxSearchResult + "\">Play</a></u>) (<u><a href=\"event:C" + jukeBoxSearchResult + "\">Cue</a></u>)</B>";
               maintext.htmlText += _loc5_ + "\n";
               maintext.scrollV = maintext.numLines - 1;
               if(!SoundManager.isMuted)
               {
                  _loc6_ = new SoundChatMessage();
                  _loc6_.play();
               }
               GameSession.networkEngine.sendStream.send("recvChatMessageClient",id,_loc4_);
            };
            loader = new URLLoader();
            loader.addEventListener(Event.COMPLETE,loadJSON);
            loader.load(new URLRequest("https://www.googleapis.com/youtube/v3/videos?part=snippet&id=" + jukeBoxSearchResult + "&key=" + youtubeApiKey));
         }
         else
         {
            this.displayChatMessage(id,message);
            GameSession.networkEngine.sendStream.send("recvChatMessageClient",id,message);
         }
      }
      
      public function displayChatMessage(param1:Number, param2:String) : *
      {
         var _loc4_:Sound = null;
         var _loc5_:Array = null;
         var _loc3_:String = this.escapeHtmlBrackets(param2);
         this.maintext.htmlText += "<font color=\'" + $nameTextColor + "\'><B>&lt;" + GameSession.players[param1].userName + "&gt;</font><font color=\'" + messageTextColor + "\'> " + _loc3_ + "</B></font>\n";
         this.maintext.scrollV = this.maintext.numLines - 1;
         if(!SoundManager.isMuted)
         {
            _loc4_ = new SoundChatMessage();
            _loc4_.play();
         }
         if(this.maintext.numLines > 20)
         {
            _loc5_ = this.maintext.htmlText.split("<TEXTFORMAT LEADING=\"2\">");
            _loc5_.shift();
            _loc5_.shift();
            this.maintext.htmlText = _loc5_.join("<TEXTFORMAT LEADING=\"2\">");
         }
      }
      
      private function escapeHtmlBrackets(param1:String) : String
      {
         param1 = param1.replace(/</g,"&lt;");
         return param1.replace(/>/g,"&gt;");
      }
      
      private function onChatLinkClicked(param1:TextEvent) : *
      {
         var _loc3_:Sound = null;
         if(!SoundManager.isMuted)
         {
            _loc3_ = new click1();
            _loc3_.play();
         }
         var _loc2_:String = param1.text.substr(1,11);
         if(param1.text.substr(0,1) == "P")
         {
            this.jukeboxPlayer.addToPlaylist(_loc2_);
            this.jukeboxPlayer.playLastQueued();
         }
         else
         {
            this.jukeboxPlayer.addToPlaylist(_loc2_);
         }
      }
      
      public function showPlayerJoinedMessage(param1:String) : *
      {
         this.maintext.htmlText += "<font color=\'" + $nameTextColor + "\'><B>&#42;" + param1 + "</font><font color=\'" + messageTextColor + "\'> has joined the game</B></font\n";
         this.maintext.scrollV = this.maintext.numLines - 2;
      }
      
      public function showPlayerLeftMessage(param1:String) : *
      {
         this.maintext.htmlText += "<font color=\'" + $nameTextColor + "\'><B>&#42;" + param1 + "</font><font color=\'" + messageTextColor + "\'> has left the game</B></font>\n";
         this.maintext.scrollV = this.maintext.numLines - 2;
      }
      
      public function showKillMessage(param1:Number, param2:Number, param3:Class) : *
      {
         if(param2 == -99)
         {
            this.maintext.htmlText += "-" + GameSession.players[param1].userName + " fell off the edge\n";
            this.maintext.scrollV = this.maintext.numLines - 2;
         }
         else
         {
            this.maintext.htmlText += "-" + GameSession.players[param2].userName + " killed " + GameSession.players[param1].userName + " with " + param3.$fullName + "\n";
            this.maintext.scrollV = this.maintext.numLines - 2;
         }
      }
      
      public function flagCaptured(param1:Number, param2:Number) : *
      {
         this.maintext.htmlText += "<font color=\'" + $nameTextColor + "\'><B>" + GameSession.players[param1].userName + "</font><font color=\'" + messageTextColor + "\'> captured team " + String(param2) + "\'s flag!</B></font>\n";
         this.maintext.scrollV = this.maintext.numLines - 2;
      }
      
      private function updateSongTimeText() : *
      {
         var _loc1_:Number = Math.floor(this.jukeboxPlayer.getPlaybackTime());
         var _loc2_:Number = Math.floor(this.jukeboxPlayer.getVideoDuration());
         var _loc3_:* = ChazTools.secondsToTimeString(_loc1_);
         var _loc4_:* = ChazTools.secondsToTimeString(_loc2_);
         this.songTimeText.text = _loc3_ + " / " + _loc4_;
      }
      
      private function onPvpToggleClicked(param1:MouseEvent) : *
      {
         if(!this.roomSettingsLockedFlag)
         {
            dispatchEvent(new Event("pvpClicked"));
         }
      }
      
      private function onEditToggleClicked(param1:MouseEvent) : *
      {
         if(!this.roomSettingsLockedFlag)
         {
            dispatchEvent(new Event("editClicked"));
         }
      }
      
      private function onTerrainToggleClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("terrainClicked"));
      }
      
      private function onModeToggleClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("modeClicked"));
      }
      
      public function destroy() : *
      {
         removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.inputtext.removeEventListener(FocusEvent.FOCUS_IN,this.onChatInputFocusChanged);
         this.inputtext.removeEventListener(FocusEvent.FOCUS_OUT,this.onChatInputFocusChanged);
         stage.removeEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp);
         this.joinbutton.removeEventListener(MouseEvent.CLICK,this.onMainMenuButtonClicked);
         this.joinbutton.removeEventListener(MouseEvent.ROLL_OVER,this.onMainMenuButtonRollOver);
         stage.removeEventListener(MouseEvent.MOUSE_UP,this.onVolumeKnobMouseUp);
         stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onVolumeKnobDrag);
         this.jukeboxPlayer.removeEventListener(VideoTitleEvent.GOT_TITLE,this.onSongTitleReceived);
         this.jukeboxPlayer.removeEventListener("startedPlaying",this.onJukeboxPlayStateChanged);
         this.jukeboxPlayer.removeEventListener("finishedPlaying",this.onJukeboxPlayStateChanged);
         this.volumeKnob.removeEventListener(MouseEvent.MOUSE_DOWN,this.onVolumeKnobMouseDown);
         this.jukeboxprevbutton.removeEventListener(MouseEvent.CLICK,this.onJukeboxPrevNextClicked);
         this.jukeboxNextButton.removeEventListener(MouseEvent.CLICK,this.onJukeboxPrevNextClicked);
         this.jukeboxLoopButton.removeEventListener(MouseEvent.CLICK,this.onJukeboxLoopClicked);
         this.jukeboxStopButton.removeEventListener(MouseEvent.CLICK,this.onJukeboxStopClicked);
         this.maintext.removeEventListener(TextEvent.LINK,this.onChatLinkClicked);
         clearInterval(this.songTimeInterval);
         this.songTimeInterval = null;
         this.jukeboxPlayer.destroy();
         this.jukeboxPlayer = null;
         FpsCounter.removeEventListener(FpsEvent.NEW_FPS_VALUE,this.onFpsUpdate);
      }
      
      public function get jukeboxState() : JukeBoxData
      {
         var _loc1_:JukeBoxData = new JukeBoxData();
         _loc1_.playVideoID = this.jukeboxPlayer.currentVideoID;
         _loc1_.videoTimeSeconds = Math.floor(this.jukeboxPlayer.getPlaybackTime());
         _loc1_.loop = this.jukeboxPlayer.loop;
         _loc1_.isVideoPlaying = this.jukeboxPlayer.isVideoPlaying;
         return _loc1_;
      }
      
      public function set jukeboxState(param1:JukeBoxData) : *
      {
         if(param1.playVideoID != "")
         {
            this.jukeboxPlayer.playVideoID(param1.playVideoID,param1.videoTimeSeconds);
            if(param1.isVideoPlaying == false)
            {
               this.jukeboxPlayer.stopJukebox();
            }
            this.jukeboxPlayer.loop = param1.loop;
            if(this.jukeboxPlayer.loop)
            {
               this.showLoopOnIcon();
            }
            else
            {
               this.showLoopOffIcon();
            }
         }
      }
      
      private function onJukeboxPrevNextClicked(param1:MouseEvent) : *
      {
         if(param1.target.name == "jukeboxprevbutton")
         {
            this.jukeboxPlayer.playPrevious();
         }
         else
         {
            this.jukeboxPlayer.playNext();
         }
      }
      
      private function onJukeboxLoopClicked(param1:MouseEvent) : *
      {
         this.jukeboxPlayer.loop = !this.jukeboxPlayer.loop;
         if(this.jukeboxPlayer.loop)
         {
            this.showLoopOnIcon();
         }
         else
         {
            this.showLoopOffIcon();
         }
         GameSession.networkEngine.sendStream.send("recvToggleLoop",this.jukeboxPlayer.loop);
      }
      
      private function showLoopOnIcon() : *
      {
         this.jukeboxLoopButton.upState = new Bitmap(new BitmapJukeboxLoopOn());
         this.jukeboxLoopButton.overState = new Bitmap(new BitmapJukeboxLoopOn());
      }
      
      private function showLoopOffIcon() : *
      {
         this.jukeboxLoopButton.upState = new Bitmap(new BitmapJukeboxLoopOffUp());
         this.jukeboxLoopButton.overState = new Bitmap(new BitmapJukeboxLoopOffOver());
      }
      
      public function recvToggleLoop(param1:Boolean) : *
      {
         this.jukeboxPlayer.loop = param1;
         if(this.jukeboxPlayer.loop)
         {
            this.showLoopOnIcon();
         }
         else
         {
            this.showLoopOffIcon();
         }
      }
      
      private function onJukeboxStopClicked(param1:MouseEvent) : *
      {
         this.jukeboxPlayer.stopJukebox();
      }
      
      private function onVolumeKnobMouseDown(param1:MouseEvent) : *
      {
         stage.addEventListener(MouseEvent.MOUSE_UP,this.onVolumeKnobMouseUp);
         stage.addEventListener(MouseEvent.MOUSE_MOVE,this.onVolumeKnobDrag);
         this.volumeDragStartX = param1.stageX;
         this.volumeDragStartVolume = this.jukeboxPlayer.volume;
         this.volumeDragOffsetX = param1.localX;
      }
      
      private function onVolumeKnobDrag(param1:MouseEvent) : *
      {
         this.volumeKnob.x = Math.min(Math.max(param1.stageX - this.volumeDragOffsetX,this.volumeKnobMinX),this.volumeKnobMaxX);
         var _loc2_:Number = (this.volumeKnob.x - this.volumeKnobMinX) / (this.volumeKnobMaxX - this.volumeKnobMinX);
         this.jukeboxPlayer.volume = _loc2_ * 100;
      }
      
      public function recvJukeBoxSong(param1:String) : *
      {
         this.jukeboxPlayer.playVideoID(param1);
      }
      
      public function recvStopSong() : *
      {
         this.jukeboxPlayer.stopJukebox();
      }
      
      private function onVolumeKnobMouseUp(param1:MouseEvent) : *
      {
         stage.removeEventListener(MouseEvent.MOUSE_UP,this.onVolumeKnobMouseUp);
         stage.removeEventListener(MouseEvent.MOUSE_MOVE,this.onVolumeKnobDrag);
      }
      
      private function onSongTitleReceived(param1:VideoTitleEvent) : *
      {
         this.songTitleText.text = param1.title;
      }
      
      public function updateRoomToggles(param1:Boolean, param2:Boolean, param3:Boolean, param4:Boolean) : *
      {
         if(param1)
         {
            this.editToggle.setToggleOn(true);
            this.editToggle.updateText("Edit On");
         }
         else
         {
            this.editToggle.setToggleOn(false);
            this.editToggle.updateText("Edit Off");
         }
         if(param2)
         {
            this.pvpToggle.setToggleOn(true);
            if(param3)
            {
               this.pvpToggle.updateText("PVP On: Teams");
            }
            else
            {
               this.pvpToggle.updateText("PVP On: FFA");
            }
         }
         else
         {
            this.pvpToggle.setToggleOn(false);
            this.pvpToggle.updateText("PVP Off");
         }
         if(param4)
         {
            this.terrainDamageToggle.setToggleOn(true);
            this.terrainDamageToggle.updateText("Terrain Dmg On");
         }
         else
         {
            this.terrainDamageToggle.setToggleOn(false);
            this.terrainDamageToggle.updateText("Terrain Dmg Off");
         }
      }
      
      public function set areRoomSettingsLocked(param1:Boolean) : *
      {
         this.roomSettingsLockedFlag = param1;
         if(this.roomSettingsLockedFlag)
         {
            this.editToggle.mouseEnabled = false;
            this.pvpToggle.mouseEnabled = false;
         }
         else if(GameSession.localPlayerIndex == 0)
         {
            this.editToggle.mouseEnabled = true;
            this.pvpToggle.mouseEnabled = true;
         }
      }
      
      public function addSystemMessage(param1:String) : *
      {
         this.maintext.htmlText += "<B>" + param1 + "</B>\n";
         this.maintext.scrollV = this.maintext.numLines - 2;
      }
   }
}

