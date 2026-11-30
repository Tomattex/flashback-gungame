// Readable reference copy - original obfuscated name: §_-Fr§
package
{
   import caurina_transitions.Tweener;
   import emblems.EmblemView;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.filters.DropShadowFilter;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.text.TextField;
   import flash.utils.clearTimeout;
   import flash.utils.getDefinitionByName;
   import flash.utils.setTimeout;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol659")]
   public class XpBar extends MovieClip
   {
      
      public static var CLAN_EMBLEM_SCALE:Number = 0.04;
      
      public var goldIcon:MovieClip;
      
      public var goldAmountText:TextField;
      
      public var subTextField:TextField;
      
      public var line:MovieClip;
      
      public var xpBarFill:MovieClip;
      
      public var clanInfoText:TextField;
      
      public var limittext1:TextField;
      
      public var limittext2:TextField;
      
      private var targetXp:Number;
      
      private var targetLevel:Number;
      
      private var targetClanXp:Number;
      
      private var targetGold:Number;
      
      private var _xp:Number;
      
      private var _level:Number;
      
      private var displayedClanXp:Number;
      
      private var displayedGold:Number;
      
      private var _levelUpGraphic1:Bitmap = new Bitmap(new LevelUpBitmapData());
      
      private var _levelUpGraphic2:Sprite;
      
      private var isXpTickSoundPlaying:Boolean = false;
      
      private var xpTickSound:Sound = new SoundXpTick();
      
      private var xpTickChannel:SoundChannel = new SoundChannel();
      
      private var levelUpTimeout:*;
      
      private var isDailyLimitShown:Boolean = false;
      
      private var shownDailyLimitSeconds:Number;
      
      private var xpBarClanEmblem:EmblemView;
      
      private var hasClanEmblem:Boolean;
      
      private var xpBarFrameCounter:Number = 0;
      
      public function XpBar()
      {
         super();
         addEventListener(Event.ENTER_FRAME,this.stepFrame);
         this.xpBarFill.mask = this.line;
         this.limittext2.visible = false;
         this.limittext1.visible = false;
         if(GunGameMain.localPlayerAccount.playerStats.emblemData)
         {
            this.xpBarClanEmblem = new EmblemView(GunGameMain.localPlayerAccount.playerStats.emblemData);
            this.xpBarClanEmblem.scaleX = this.xpBarClanEmblem.scaleY = CLAN_EMBLEM_SCALE;
            addChild(this.xpBarClanEmblem);
            this.xpBarClanEmblem.x = 113;
            this.xpBarClanEmblem.y = 18;
            this.hasClanEmblem = true;
         }
         else
         {
            this.clanInfoText.text = "No Clan";
            this.hasClanEmblem = false;
         }
      }
      
      public function initialize(param1:Number, param2:Number, param3:Number, param4:Number) : *
      {
         this._xp = param1;
         this._level = param2;
         this.displayedClanXp = param3;
         this.displayedGold = param4;
         this.redrawXpBar();
      }
      
      public function setDisplayedXp(param1:Number) : *
      {
         this._xp = param1;
         this.redrawXpBar();
      }
      
      public function setXpTargets(param1:Number, param2:Number, param3:Number, param4:Number) : *
      {
         this.targetXp = param1;
         this.targetLevel = param2;
         this.targetClanXp = param3;
         this.targetGold = param4;
      }
      
      private function stepFrame(param1:Event) : *
      {
         ++this.xpBarFrameCounter;
         if(this._level < this.targetLevel)
         {
            if(this._xp < PlayerStats.XP_PER_LEVEL[this._level].real)
            {
               ++this._xp;
               this.redrawXpBar();
               this.startSound();
            }
            else if(this._xp == PlayerStats.XP_PER_LEVEL[this._level].real)
            {
               this._xp = 0;
               ++this._level;
               this.levelUpTimeout = setTimeout(this.showLevelUpGraphic1,1300);
               this.redrawXpBar();
               this.startSound();
            }
         }
         else if(this._level == this.targetLevel)
         {
            if(this._xp < this.targetXp)
            {
               ++this._xp;
               this.redrawXpBar();
               this.startSound();
            }
            else
            {
               this.stopSound();
            }
         }
         if(GunGameMain.localPlayerAccount.secondsUntilDailyReset != this.shownDailyLimitSeconds)
         {
            this.shownDailyLimitSeconds = GunGameMain.localPlayerAccount.secondsUntilDailyReset;
            if(GunGameMain.localPlayerAccount.loggedIn)
            {
               this.limittext2.text = "More in " + ChazTools.secondsToHourMinsString(this.shownDailyLimitSeconds);
            }
            else
            {
               this.limittext2.text = "Please register";
            }
         }
         if(this._level == this.targetLevel && this._xp == this.targetXp || isNaN(this.targetLevel) && isNaN(this.targetXp))
         {
            if(GunGameMain.localPlayerAccount.playerStats.totalXp >= GunGameMain.localPlayerAccount.playerStats.todaysMaxXp)
            {
               if(!this.isDailyLimitShown)
               {
                  this.isDailyLimitShown = true;
                  this.showDailyLimitMessage();
               }
            }
            else if(this.isDailyLimitShown)
            {
               this.isDailyLimitShown = false;
               this.hideDailyLimitMessage();
            }
         }
         if(this.displayedClanXp < this.targetClanXp)
         {
            ++this.displayedClanXp;
            this.clanInfoText.text = ChazTools.numberToCommaString(this.displayedClanXp);
            this.layoutClanInfo();
         }
         if(this.displayedGold < this.targetGold && this.xpBarFrameCounter % 2 == 0)
         {
            ++this.displayedGold;
            this.goldAmountText.text = ChazTools.numberToCommaString(this.displayedGold);
            this.layoutGoldText();
         }
      }
      
      private function showDailyLimitMessage() : *
      {
         this.limittext1.visible = true;
         this.limittext2.visible = true;
         this.subTextField.visible = false;
         this.limittext1.alpha = 0;
         this.limittext2.alpha = 0;
         this.limitAnimation1();
      }
      
      private function limitAnimation1() : *
      {
         Tweener.addTween(this.limittext1,{
            "alpha":1,
            "time":1,
            "transition":"linear",
            "onComplete":this.limitAnimation2
         });
      }
      
      private function limitAnimation2() : *
      {
         Tweener.addTween(this.limittext1,{
            "alpha":0,
            "time":1,
            "delay":3,
            "transition":"linear",
            "onComplete":this.limitAnimation3
         });
      }
      
      private function limitAnimation3() : *
      {
         Tweener.addTween(this.limittext2,{
            "alpha":1,
            "time":1,
            "transition":"linear",
            "onComplete":this.limitAnimation4
         });
      }
      
      private function limitAnimation4() : *
      {
         Tweener.addTween(this.limittext2,{
            "alpha":0,
            "time":1,
            "delay":3,
            "transition":"linear",
            "onComplete":this.limitAnimation1
         });
      }
      
      private function hideDailyLimitMessage() : *
      {
         this.limittext1.visible = false;
         this.limittext2.visible = false;
         this.subTextField.visible = true;
         Tweener.removeTweens(this.limittext1);
         Tweener.removeTweens(this.limittext2);
      }
      
      private function redrawXpBar() : *
      {
         var _loc1_:Number = PlayerStats.XP_PER_LEVEL[this._level].real;
         this.line.width = Math.max(1,this._xp / _loc1_ * 481);
         this.subTextField.text = this._xp + "/" + _loc1_;
         if(this.hasClanEmblem)
         {
            this.clanInfoText.text = ChazTools.numberToCommaString(this.displayedClanXp);
            this.layoutClanInfo();
         }
         this.goldAmountText.text = ChazTools.numberToCommaString(this.displayedGold);
         this.layoutGoldText();
      }
      
      private function layoutGoldText() : *
      {
         var _loc1_:Number = this.goldAmountText.textWidth + this.goldIcon.width;
         this.goldIcon.x = -216 + (76 - _loc1_) / 2;
         this.goldAmountText.x = this.goldIcon.x + this.goldIcon.width / 2;
      }
      
      private function layoutClanInfo() : *
      {
         if(!this.xpBarClanEmblem)
         {
            return;
         }
         var _loc1_:Number = this.clanInfoText.textWidth + 6;
         this.xpBarClanEmblem.x = 146 + (76 - _loc1_) / 2 - 6;
         this.clanInfoText.x = this.xpBarClanEmblem.x + 14;
      }
      
      private function showLevelUpGraphic1() : *
      {
         addChild(this._levelUpGraphic1);
         this._levelUpGraphic1.x = -this._levelUpGraphic1.width / 2;
         this._levelUpGraphic1.y = -50;
         this._levelUpGraphic1.alpha = 1;
         Tweener.addTween(this._levelUpGraphic1,{
            "y":40,
            "time":1.5,
            "transition":"easeOutElastic",
            "onComplete":this.fadeLevelUpGraphic1
         });
         var _loc1_:Sound = new LevelUpWav();
         if(!SoundManager.isMuted)
         {
            _loc1_.play();
         }
      }
      
      private function fadeLevelUpGraphic1() : *
      {
         Tweener.addTween(this._levelUpGraphic1,{
            "alpha":0,
            "time":0.4,
            "delay":1,
            "transition":"linear",
            "onComplete":this.removeLevelUpGraphic1
         });
      }
      
      private function removeLevelUpGraphic1() : *
      {
         removeChild(this._levelUpGraphic1);
         this.showLevelUpGraphic2();
      }
      
      private function showLevelUpGraphic2() : *
      {
         var _loc1_:Class = getDefinitionByName("lt" + String(this._level)) as Class;
         var _loc2_:Class = getDefinitionByName("li" + String(this._level)) as Class;
         var _loc3_:Bitmap = new Bitmap(new _loc1_());
         var _loc4_:Bitmap = new Bitmap(new _loc2_());
         _loc4_.smoothing = true;
         _loc4_.x = (_loc3_.width - _loc4_.width) / 2;
         _loc4_.y = _loc3_.height + 5;
         var _loc5_:DropShadowFilter = new DropShadowFilter();
         _loc5_.distance = 5;
         _loc5_.color = 0;
         _loc5_.blurX = 5;
         _loc5_.blurY = 5;
         _loc5_.quality = 2;
         _loc4_.filters = [_loc5_];
         this._levelUpGraphic2 = new Sprite();
         this._levelUpGraphic2.addChild(_loc3_);
         this._levelUpGraphic2.addChild(_loc4_);
         this._levelUpGraphic2.y = 40;
         this._levelUpGraphic2.alpha = 0;
         this._levelUpGraphic2.x = -this._levelUpGraphic2.width / 2;
         addChild(this._levelUpGraphic2);
         Tweener.addTween(this._levelUpGraphic2,{
            "alpha":1,
            "time":0.3,
            "transition":"easeinexpo",
            "onComplete":this.fadeLevelUpGraphic2
         });
         var _loc6_:Sound = new bassRiser1();
         if(!SoundManager.isMuted)
         {
            _loc6_.play();
         }
      }
      
      private function fadeLevelUpGraphic2() : *
      {
         Tweener.addTween(this._levelUpGraphic2,{
            "alpha":0,
            "time":1,
            "delay":3,
            "transition":"linear",
            "onComplete":this.removeLevelUpGraphic2
         });
      }
      
      private function removeLevelUpGraphic2() : *
      {
         removeChild(this._levelUpGraphic2);
      }
      
      private function startSound() : *
      {
         if(!this.isXpTickSoundPlaying && !SoundManager.isMuted)
         {
            this.xpTickChannel = this.xpTickSound.play(0,30);
            this.isXpTickSoundPlaying = true;
         }
      }
      
      private function stopSound() : *
      {
         if(this.isXpTickSoundPlaying)
         {
            this.xpTickChannel.stop();
            this.isXpTickSoundPlaying = false;
         }
      }
      
      public function destroy() : *
      {
         clearTimeout(this.levelUpTimeout);
         Tweener.removeTweens(this.limittext1);
         Tweener.removeTweens(this.limittext2);
      }
   }
}

