// Readable reference copy - original obfuscated name: §_-BY§
package
{
   import flash.display.Sprite;
   import flash.utils.Timer;
   
   public class MatchScoreboard extends Sprite
   {
      
      public static var scoreRowGap:Number = 1;
      
      public static var maxScoreNameLength:Number = 11;
      
      private var scoreEntries:Array;
      
      private var highlightedPlayerName:String;
      
      private var visibleRowCount:Number;
      
      private var _timer:Timer;
      
      private var secondsRemaining:Number;
      
      private var rowItems:Array;
      
      private var scoreboardFooter:ScoreboardFooterClip;
      
      private var _scoreLimit:Number;
      
      public function MatchScoreboard(param1:Array, param2:String, param3:Number, param4:Number, param5:Number)
      {
         super();
         this.highlightedPlayerName = param2;
         this.visibleRowCount = param3;
         this.secondsRemaining = 300;
         this._scoreLimit = param5;
         this.rowItems = new Array();
         var _loc6_:* = 0;
         while(_loc6_ < this.visibleRowCount)
         {
            this.rowItems[_loc6_] = new ScoreboardRowClip();
            this.rowItems[_loc6_].y = _loc6_ * (this.rowItems[_loc6_].height + scoreRowGap);
            addChild(this.rowItems[_loc6_]);
            _loc6_++;
         }
         this.scoreboardFooter = new ScoreboardFooterClip();
         this.scoreboardFooter.y = this.visibleRowCount * (this.rowItems[0].height + scoreRowGap);
         addChild(this.scoreboardFooter);
         this.updateScoreboard(param1);
      }
      
      public function changeShowName(param1:String) : *
      {
         this.highlightedPlayerName = param1;
         this.updateScoreboard(this.scoreEntries);
      }
      
      public function setTimeRemaining(param1:Number) : *
      {
         this.secondsRemaining = param1;
         var _loc2_:String = "";
         if(param1 <= 10 && (param1 % 2 == 0 || param1 < 0))
         {
            _loc2_ = "<font color=\'#FF6666\'>";
         }
         this.scoreboardFooter.timeRemainingText.htmlText = _loc2_ + ChazTools.secondsToTimeString(Math.max(0,this.secondsRemaining));
      }
      
      public function setScoreLimit(param1:Number) : *
      {
         this._scoreLimit = param1;
         this.scoreboardFooter.limitValueText.text = "Score limit: " + String(param1);
      }
      
      public function updateScoreboard(param1:Array) : *
      {
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:* = undefined;
         var _loc6_:* = undefined;
         this.scoreEntries = param1;
         var _loc2_:* = 0;
         while(_loc2_ < this.scoreEntries.length)
         {
            _loc3_ = maxScoreNameLength;
            if(this.scoreEntries[_loc2_].name.indexOf(">") != -1)
            {
               _loc3_ += this.scoreEntries[_loc2_].name.indexOf(">");
            }
            this.scoreEntries[_loc2_].name = param1[_loc2_].name.substr(0,_loc3_);
            _loc2_++;
         }
         if(this.highlightedPlayerName)
         {
            this.highlightedPlayerName = this.highlightedPlayerName.substr(0,_loc3_);
            _loc4_ = -1;
            _loc5_ = 0;
            while(_loc5_ < this.scoreEntries.length)
            {
               if(this.scoreEntries[_loc5_].name == this.highlightedPlayerName)
               {
                  _loc4_ = _loc5_;
                  this.scoreEntries[_loc5_].name = "<font color=\'#FFEE99\'>" + this.scoreEntries[_loc5_].name;
                  break;
               }
               _loc5_++;
            }
            if(_loc4_ == -1)
            {
               throw new Error("Could not find showName in the scores list");
            }
            if(_loc4_ < this.visibleRowCount)
            {
               _loc6_ = 0;
               while(_loc6_ < this.rowItems.length)
               {
                  if(this.scoreEntries[_loc6_])
                  {
                     this.rowItems[_loc6_].positiontext.text = String(_loc6_ + 1);
                     this.rowItems[_loc6_].maintext.htmlText = this.scoreEntries[_loc6_].name + " (" + this.scoreEntries[_loc6_].score + ")";
                  }
                  else
                  {
                     this.rowItems[_loc6_].positiontext.text = "-";
                     this.rowItems[_loc6_].maintext.htmlText = "";
                  }
                  _loc6_++;
               }
            }
            else
            {
               _loc6_ = 0;
               while(_loc6_ < this.rowItems.length - 1)
               {
                  this.rowItems[_loc6_].positiontext.text = String(_loc6_ + 1);
                  this.rowItems[_loc6_].maintext.htmlText = this.scoreEntries[_loc6_].name + " (" + this.scoreEntries[_loc6_].score + ")";
                  _loc6_++;
               }
               this.rowItems[_loc6_].positiontext.text = String(_loc4_ + 1);
               this.rowItems[_loc6_].maintext.htmlText = this.scoreEntries[_loc4_].name + " (" + this.scoreEntries[_loc4_].score + ")";
            }
         }
         else
         {
            _loc6_ = 0;
            while(_loc6_ < this.rowItems.length)
            {
               if(this.scoreEntries[_loc6_])
               {
                  this.rowItems[_loc6_].positiontext.text = String(_loc6_ + 1);
                  this.rowItems[_loc6_].maintext.htmlText = this.scoreEntries[_loc6_].name + " (" + this.scoreEntries[_loc6_].score + ")";
               }
               else
               {
                  this.rowItems[_loc6_].positiontext.text = "-";
                  this.rowItems[_loc6_].maintext.htmlText = "";
               }
               _loc6_++;
            }
         }
      }
      
      public function destroy() : *
      {
         var _loc1_:* = 0;
         while(_loc1_ < this.rowItems.length)
         {
            removeChild(this.rowItems[_loc1_]);
            this.rowItems[_loc1_] = null;
            _loc1_++;
         }
         this.rowItems = null;
         this.scoreEntries = null;
      }
   }
}

