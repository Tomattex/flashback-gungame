// Readable reference copy - original obfuscated name: §_-1g§.§_-Ce§
package scoreboardui
{
   import choicedialog.TwoButtonMessageBox;
   import gamemodes.*;
   import events.KickButtonEvent;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.utils.Timer;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol850")]
   public class ScoreboardPanel extends MovieClip
   {
      
      public static var redTeamColor:Number = 13390929;
      
      public static var blueTeamColor:Number = 11664383;
      
      public static var freeForAllColor:Number = 0;
      
      public var timeRemainingText:TextField;
      
      public var titleText:TextField;
      
      private var _timer:Timer;
      
      private var gameWorld:GameWorld;
      
      private var playerRowsByTeam:Array;
      
      private var teamTotals:Array;
      
      private var yPos:Number = 90;
      
      private var teamHeaders:Array;
      
      private const MAX_ROW_Y:Number = 472;
      
      private var dialogLayer:Sprite;
      
      public function ScoreboardPanel(param1:GameWorld)
      {
         super();
         this.gameWorld = param1;
         this._timer = new Timer(1000);
         this._timer.addEventListener(TimerEvent.TIMER,this.onRefreshTimer);
         this._timer.start();
         this.dialogLayer = new Sprite();
         addChild(this.dialogLayer);
         this.buildRows();
         tabEnabled = false;
         tabChildren = false;
         this.titleText.mouseEnabled = false;
         this.timeRemainingText.mouseEnabled = false;
      }
      
      private function clearRows() : *
      {
         var _loc2_:* = undefined;
         var _loc1_:* = 0;
         while(_loc1_ < 3)
         {
            _loc2_ = 0;
            while(_loc2_ < this.playerRowsByTeam[_loc1_].length)
            {
               this.playerRowsByTeam[_loc1_][_loc2_].rowmc.destroy();
               this.playerRowsByTeam[_loc1_][_loc2_].rowmc.removeEventListener(KickButtonEvent.KICK_CLICKED,this.onKickButtonClicked);
               if(this.playerRowsByTeam[_loc1_][_loc2_].rowmc.stage)
               {
                  removeChild(this.playerRowsByTeam[_loc1_][_loc2_].rowmc);
               }
               _loc2_++;
            }
            if(this.teamHeaders[_loc1_])
            {
               if(this.teamHeaders[_loc1_].stage)
               {
                  removeChild(this.teamHeaders[_loc1_]);
               }
            }
            _loc1_++;
         }
         this.yPos = 90;
      }
      
      private function buildRows() : *
      {
         var _loc5_:* = undefined;
         var _loc6_:* = undefined;
         var _loc7_:Number = NaN;
         var _loc8_:String = null;
         var _loc9_:String = null;
         var _loc10_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:Number = NaN;
         var _loc14_:ScoreboardRow = null;
         var _loc1_:Number = this.gameWorld.gameController.timeRemaining;
         var _loc2_:Number = Math.floor(_loc1_ / 60);
         var _loc3_:Number = _loc1_ % 60;
         var _loc4_:String = String(_loc3_);
         if(_loc4_.length == 1)
         {
            _loc4_ = "0" + _loc4_;
         }
         if(_loc1_ >= 0)
         {
            this.timeRemainingText.text = String(_loc2_) + ":" + _loc4_;
         }
         else
         {
            this.timeRemainingText.text = "0:00";
         }
         this.teamHeaders = new Array();
         this.playerRowsByTeam = new Array();
         this.playerRowsByTeam[0] = new Array();
         this.playerRowsByTeam[1] = new Array();
         this.playerRowsByTeam[2] = new Array();
         this.teamTotals = [{
            "team":0,
            "score":0
         },{
            "team":1,
            "score":0
         },{
            "team":2,
            "score":0
         }];
         _loc5_ = 0;
         while(_loc5_ < GameSession.players.length)
         {
            if(Boolean(GameSession.players[_loc5_]) && GameSession.players[_loc5_].userName != "serverhost")
            {
               _loc7_ = Number(GameSession.players[_loc5_].team);
               _loc8_ = GameSession.players[_loc5_].userName;
               _loc9_ = GameSession.players[_loc5_].clanTag;
               _loc10_ = Number(GameSession.players[_loc5_].ping);
               _loc11_ = Number(GameSession.players[_loc5_].score);
               _loc12_ = Number(GameSession.players[_loc5_].deaths);
               _loc13_ = Number(GameSession.players[_loc5_].playerStats.level);
               _loc14_ = new ScoreboardRow(_loc8_,_loc9_,_loc11_,_loc12_,_loc10_,_loc7_,GameSession.players[_loc5_].playerStats.currentSetup,_loc13_,_loc5_,GameSession.players[_loc5_].countryCode);
               _loc14_.addEventListener(KickButtonEvent.KICK_CLICKED,this.onKickButtonClicked);
               this.playerRowsByTeam[_loc7_].push({
                  "rowmc":_loc14_,
                  "score":_loc11_
               });
            }
            _loc5_++;
         }
         this.playerRowsByTeam[0].sortOn("score",Array.NUMERIC | Array.DESCENDING);
         this.playerRowsByTeam[1].sortOn("score",Array.NUMERIC | Array.DESCENDING);
         this.playerRowsByTeam[2].sortOn("score",Array.NUMERIC | Array.DESCENDING);
         if(this.gameWorld.gameController is GameControllerDeathmatch)
         {
            _loc5_ = 0;
            while(_loc5_ < this.playerRowsByTeam[0].length)
            {
               this.teamTotals[0].score += this.playerRowsByTeam[0][_loc5_].rowmc.score;
               _loc5_++;
            }
         }
         else if(this.gameWorld.gameController is GameControllerTeamDeathmatch)
         {
            _loc5_ = 1;
            while(_loc5_ < 3)
            {
               this.teamTotals[_loc5_].score += this.gameWorld.gameController.scores[_loc5_];
               _loc5_++;
            }
         }
         else if(this.gameWorld.gameController is GameControllerCTF)
         {
            _loc5_ = 1;
            while(_loc5_ < 3)
            {
               this.teamTotals[_loc5_].score += this.gameWorld.gameController.scores[_loc5_];
               _loc5_++;
            }
         }
         else if(this.gameWorld.gameController is GameController)
         {
            _loc6_ = 0;
            while(_loc6_ < 3)
            {
               _loc5_ = 0;
               while(_loc5_ < this.playerRowsByTeam[_loc6_].length)
               {
                  this.teamTotals[_loc6_].score += this.playerRowsByTeam[_loc6_][_loc5_].rowmc.score;
                  _loc5_++;
               }
               _loc6_++;
            }
         }
         this.teamTotals.sortOn("score",Array.NUMERIC | Array.DESCENDING);
         _loc6_ = 0;
         while(_loc6_ < 3)
         {
            if(this.playerRowsByTeam[this.teamTotals[_loc6_].team].length > 0)
            {
               this.addTeamHeader(this.teamTotals[_loc6_].team,this.teamTotals[_loc6_].score);
               _loc5_ = 0;
               while(_loc5_ < this.playerRowsByTeam[this.teamTotals[_loc6_].team].length)
               {
                  this.addPlayerRow(this.teamTotals[_loc6_].team,_loc5_);
                  _loc5_++;
               }
            }
            _loc6_++;
         }
         setChildIndex(this.dialogLayer,this.numChildren - 1);
      }
      
      private function addTeamHeader(param1:Number, param2:Number) : *
      {
         var _loc3_:ScoreboardTeamHeader = null;
         this.yPos += 15;
         if(this.yPos < this.MAX_ROW_Y)
         {
            _loc3_ = new ScoreboardTeamHeader(param1,param2);
            addChild(_loc3_);
            _loc3_.x = 25;
            _loc3_.y = this.yPos;
            this.yPos += 35;
            this.teamHeaders[param1] = _loc3_;
         }
      }
      
      private function addPlayerRow(param1:Number, param2:Number) : *
      {
         if(this.yPos < this.MAX_ROW_Y)
         {
            addChild(this.playerRowsByTeam[param1][param2].rowmc);
            this.playerRowsByTeam[param1][param2].rowmc.x = 25;
            this.playerRowsByTeam[param1][param2].rowmc.y = this.yPos;
            this.yPos += 30;
         }
      }
      
      private function onRefreshTimer(param1:TimerEvent) : *
      {
         this.clearRows();
         this.buildRows();
      }
      
      private function onKickButtonClicked(param1:KickButtonEvent) : *
      {
         var _loc2_:String = GameSession.players[param1.targetUserID].userName;
         var _loc3_:TwoButtonMessageBox = new TwoButtonMessageBox("Kick Player","Are you sure you want to kick " + _loc2_ + "?","Cancel","Kick",true,false,param1.targetUserID);
         _loc3_.x = 165;
         _loc3_.y = 177;
         this.dialogLayer.addChild(_loc3_);
         _loc3_.addEventListener("leftClicked",this.closeKickDialog);
         _loc3_.addEventListener("rightClicked",this.onKickConfirmed);
      }
      
      private function closeKickDialog(param1:Event) : *
      {
         var _loc2_:* = param1.target;
         _loc2_.removeEventListener("leftClicked",this.closeKickDialog);
         _loc2_.removeEventListener("rightClicked",this.onKickConfirmed);
         this.dialogLayer.removeChild(_loc2_);
         _loc2_ = null;
      }
      
      private function onKickConfirmed(param1:Event) : *
      {
         dispatchEvent(new KickButtonEvent(KickButtonEvent.KICK_CLICKED,param1.target.id));
         this.closeKickDialog(param1);
      }
      
      public function destroy() : *
      {
         this._timer.stop();
         this._timer.removeEventListener(TimerEvent.TIMER,this.onRefreshTimer);
         this._timer = null;
         this.gameWorld = null;
         this.clearRows();
      }
   }
}

