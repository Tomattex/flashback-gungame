// Readable reference copy - original obfuscated name: §_-Nz§
package
{
   import levels.*;
   import events.*;
   import flash.display.Bitmap;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.text.*;
   import flash.utils.*;
   import particles.*;
   import weapons.*;
   
   public class Champion extends MovieClip
   {
      
      public static var POSITION_HISTORY_LENGTH:Number = 10;
      
      public static var unusedChampionStatic:Number = -1;
      
      public static const CONTINUOUS_FIRE_RESEND_MS:Number = 200;
      
      public static var waterDragX:Number = 0.4;
      
      public static var waterDragY:Number = 0.7;
      
      public static var waterEntrySplashSpeed:Number = 15;
      
      public static var waterExitSplashSpeed:Number = 10;
      
      public static var weaponOffsetX:Number = 10;
      
      public static var weaponOffsetY:Number = 20;
      
      public static var killCreditWindowMs:Number = 15000;
      
      private var _inputs:PlayerInputs;
      
      private var hitboxRectangle:Shape;
      
      private var _championWidth:Number = 17;
      
      private var _championHeight:Number = 32;
      
      private var jumpVelocity:Number = -10.5;
      
      private var unusedChampionMinus1_5:Number = -1.5;
      
      private var maxRunSpeed:Number = 6;
      
      private var runAcceleration:Number = 2;
      
      private var _xVelocity:Number = 0;
      
      private var _yVelocity:Number = 0;
      
      private var lastJumpTime:Number = -1000;
      
      private var jetpackDelayAfterJumpMs:Number = 250;
      
      private var jetpackOn:Boolean = false;
      
      private var levelModel:LevelData;
      
      private var _weapon:Weapon;
      
      private var _weaponArray:Array;
      
      private var _jetpack:Jetpack;
      
      private var bootsClass:Class;
      
      public var hitEffectArray:Array;
      
      private var healthValue:ProtectedNumberLight = new ProtectedNumberLight();
      
      private var maxHealthValue:ProtectedNumberLight = new ProtectedNumberLight();
      
      private var _championID:Number;
      
      private var facingDirection:String;
      
      private var loadedChampionImage:Bitmap;
      
      private var unusedChampionClip:MovieClip;
      
      private var avatarGraphic:ChampionGraphic;
      
      private var _projectileCounter:Number;
      
      private var unusedChampionNumber:Number = 0;
      
      private var lastFootstepTime:int = 0;
      
      private var footstepIntervalMs:int = 250;
      
      private var grassFootstepSounds:Array = [walkGrassSound1,walkGrassSound2,walkGrassSound3,walkGrassSound4];
      
      private var grassFootstepIndex:int = 0;
      
      private var woodFootstepSounds:Array = [walkWoodSound1,walkWoodSound2];
      
      private var woodFootstepIndex:int = 0;
      
      private var lastSentInputs:PlayerInputs;
      
      private var lastActionsFrame:Number;
      
      private var continuousFireStartSent:Boolean;
      
      private var lastContinuousSendTime:Number = 0;
      
      private var signpostStandStartTime:Number = Infinity;
      
      private var signpostReadDelayMs:Number = 600;
      
      private var currentSignpostCell:Point;
      
      public var unusedChampionPublic:Number = 0;
      
      private var _nameLabel:ChampionNameLabel;
      
      private var _maxSearchDistance:Number = 20;
      
      private var positionHistory:Array;
      
      private var preRewindPosition:Point;
      
      private var _team:Number;
      
      private var _carryingFlag:Number;
      
      private var carriedFlagBitmap:Bitmap;
      
      private var _weaponSlotActive:Number;
      
      private var pendingImpulse:Point;
      
      private var hasDied:Boolean = false;
      
      private var crouching_:Boolean = false;
      
      private var previousX:Number;
      
      private var previousY:Number;
      
      private var renderPosition:Point;
      
      private var lastRenderX:Number;
      
      private var usesTimerPhysics:Boolean = false;
      
      private var lastPhysicsModeCheck:Number = 0;
      
      private var physicsModeCheckIntervalMs:Number = 3000;
      
      private var wasOnBoostBlock:Boolean = false;
      
      private var unusedChampionCounter:Number = 0;
      
      private var inWater:Boolean;
      
      private var lastAttackerID:Number = -1;
      
      private var lastAttackTime:Number = 0;
      
      public var rankText:String = "";
      
      private var useSpriteSheet:Boolean = false;
      
      private var spriteAnimator:SpriteSheetAnimation;
      
      public function Champion(param1:LevelData, param2:PlayerInputs, param3:Number, param4:Point, param5:Number, param6:ChampionGraphicData, param7:Boolean)
      {
         super();
         this.levelModel = param1;
         this._inputs = param2;
         this._championID = param3;
         this._team = param5;
         this.useSpriteSheet = param7;
         if(this.useSpriteSheet)
         {
            this._championHeight = 32;
            this.crouching_ = true;
            this._championWidth = 22;
         }
         this.hitEffectArray = new Array();
         this.maxHealthValue.real = 100;
         this.healthValue.real = this.maxHealthValue.real;
         this.hitboxRectangle = new Shape();
         if(this._team == 0)
         {
            this.hitboxRectangle.graphics.beginFill(7803153);
         }
         else if(this._team == 1)
         {
            this.hitboxRectangle.graphics.beginFill(15520776);
         }
         else if(this._team == 2)
         {
            this.hitboxRectangle.graphics.beginFill(5753677);
         }
         this.hitboxRectangle.graphics.drawRect(0,0,this._championWidth,this._championHeight);
         this.hitboxRectangle.graphics.endFill();
         if(this.useSpriteSheet)
         {
            if(GunGameMain.$showChampionRectangle)
            {
               addChild(this.hitboxRectangle);
            }
            if(GunGameMain.$SpriteBMD)
            {
               this.spriteAnimator = new SpriteSheetAnimation(GunGameMain.$SpriteBMD,GunGameMain.$SpriteAnimationTimeGap,GunGameMain.$SpriteRunStart,GunGameMain.$SpriteCrouchIdleStart,GunGameMain.$SpriteCrouchStart,GunGameMain.$SpriteMidAirStart,GunGameMain.$SpriteTotalFrames,GunGameMain.$SpriteWidth,GunGameMain.$SpriteHeight);
            }
            this.spriteAnimator.x = -3;
            this.spriteAnimator.y = 2;
            addChild(this.spriteAnimator);
         }
         this.setTimerPhysics(false);
         this.x = param4.x;
         this.y = param4.y;
         this.renderPosition = new Point(this.x,this.y);
         this.facingDirection = "right";
         this._weaponSlotActive = 0;
         this._weaponArray = new Array();
         this._weaponArray[0] = new Weapon(GameSession.players[this._championID].weaponArray[0],this._championID,this._inputs,this.useSpriteSheet);
         this._weaponArray[1] = new Weapon(GameSession.players[this._championID].weaponArray[1],this._championID,this._inputs,this.useSpriteSheet);
         this._weapon = this._weaponArray[this._weaponSlotActive];
         addChild(this._weapon);
         this._weapon.y = weaponOffsetY;
         this._weapon.x = weaponOffsetX;
         this.avatarGraphic = new ChampionGraphic(param6,this.levelModel.blockBaseBrightness);
         addChild(this.avatarGraphic);
         if(this.useSpriteSheet)
         {
            this.avatarGraphic.alpha = 0;
         }
         this._projectileCounter = 0;
         this._jetpack = new GameSession.players[this._championID].jetpack();
         this.bootsClass = GameSession.players[this._championID].boots;
         this.continuousFireStartSent = false;
         this.lastSentInputs = new PlayerInputs();
         this._nameLabel = new ChampionNameLabel();
         this._nameLabel.textbox.text = GameSession.players[this._championID].userName;
         this._nameLabel.x = this._championWidth / 2;
         this._nameLabel.y = -15;
         if(this._team == 1)
         {
            this._nameLabel.textbox.textColor = 6604287;
         }
         else if(this._team == 2)
         {
            this._nameLabel.textbox.textColor = 16757685;
         }
         addChild(this._nameLabel);
         this.positionHistory = new Array(POSITION_HISTORY_LENGTH);
         this.recordPositionHistory();
         this._carryingFlag = 0;
         this.pendingImpulse = new Point();
      }
      
      public function setTimerPhysics(param1:Boolean) : *
      {
         if(param1)
         {
            removeEventListener(Event.ENTER_FRAME,this.stepFrame);
            PhysicsTicker.addEventListener("timerFramePhysics",this.stepFrame);
            PhysicsTicker.addEventListener("timerFrameGraphics",this.onGraphicsFrame);
            this.usesTimerPhysics = true;
         }
         else
         {
            addEventListener(Event.ENTER_FRAME,this.stepFrame);
            PhysicsTicker.removeEventListener("timerFramePhysics",this.stepFrame);
            PhysicsTicker.removeEventListener("timerFrameGraphics",this.onGraphicsFrame);
            this.usesTimerPhysics = false;
            this.renderPosition = new Point(0,0);
         }
      }
      
      public function get fullState() : Object
      {
         var _loc1_:Object = new Object();
         _loc1_.x = this.x;
         _loc1_.y = this.y;
         _loc1_.xVel = this._xVelocity;
         _loc1_.yVel = this._yVelocity;
         _loc1_.timeSinceLastJump = getTimer() - this.lastJumpTime;
         _loc1_.jetpackCurrentlyOn = this.jetpackOn;
         _loc1_.health = this.healthValue.real;
         _loc1_.fuelRemaining = this._jetpack.fuelRemaining;
         _loc1_.team = this.team;
         _loc1_.carryingFlag = this._carryingFlag;
         _loc1_.weaponSlot = this._weaponSlotActive;
         return _loc1_;
      }
      
      public function set fullState(param1:Object) : *
      {
         this.x = param1.x;
         this.y = param1.y;
         this._xVelocity = param1.xVel;
         this._yVelocity = param1.yVel;
         this.lastJumpTime = getTimer() - param1.timeSinceLastJump;
         this.jetpackOn = param1.jetpackCurrentlyOn;
         this.healthValue.real = param1.health;
         this._jetpack.fuelRemaining = param1.fuelRemaining;
         this._carryingFlag = param1.carryingFlag;
         this.setJetpackEffects(this.jetpackOn);
         this.updateCarriedFlagGraphic(this._carryingFlag);
         this._weaponSlotActive = param1.weaponSlot;
         this.newSwapWeapon(this._weaponSlotActive);
      }
      
      public function destroy() : *
      {
         removeEventListener(Event.ENTER_FRAME,this.stepFrame);
         PhysicsTicker.removeEventListener("timerFramePhysics",this.stepFrame);
         PhysicsTicker.removeEventListener("timerFrameGraphics",this.onGraphicsFrame);
         this.levelModel = null;
         this._inputs = null;
         this._weapon.destroy();
         this._weapon = null;
         removeChild(this._nameLabel);
         this._nameLabel = null;
         if(this.spriteAnimator)
         {
            this.spriteAnimator.destroy();
            this.spriteAnimator = null;
         }
      }
      
      public function cycleWeaponSlot() : Number
      {
         if(++this._weaponSlotActive == 2)
         {
            this._weaponSlotActive = 0;
         }
         this.newSwapWeapon(this._weaponSlotActive);
         return this._weaponSlotActive;
      }
      
      public function newSwapWeapon(param1:Number) : *
      {
         this._weaponSlotActive = param1;
         this._inputs.firePressed = false;
         removeChild(this._weapon);
         this._weapon = this._weaponArray[param1];
         addChild(this._weapon);
         this._weapon.y = weaponOffsetY;
         this._weapon.x = weaponOffsetX;
         this.setChildIndex(this._weapon,this.numChildren - 1);
      }
      
      public function replaceActiveWeapon(param1:Class) : *
      {
         this._inputs.firePressed = false;
         removeChild(this._weapon);
         this._weapon.destroy();
         this._weapon = null;
         this._weapon = new Weapon(param1,this._championID,this._inputs,this.useSpriteSheet);
         this._weapon.y = weaponOffsetY;
         this._weapon.x = weaponOffsetX;
         addChild(this._weapon);
         this.setChildIndex(this._weapon,0);
      }
      
      private function championImageLoadComplete(param1:Event) : *
      {
         this.loadedChampionImage = new Bitmap(param1.target.content.bitmapData);
         addChild(this.loadedChampionImage);
         this.loadedChampionImage.width = this._championWidth + 2;
         this.loadedChampionImage.height = this._championHeight;
      }
      
      private function stepFrame(param1:Event) : void
      {
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc13_:* = undefined;
         var _loc18_:Number = NaN;
         var _loc19_:Number = NaN;
         var _loc27_:* = undefined;
         var _loc28_:Number = NaN;
         var _loc29_:Number = NaN;
         var _loc30_:Number = NaN;
         var _loc31_:Number = NaN;
         var _loc32_:Boolean = false;
         var _loc33_:String = null;
         var _loc34_:Point = null;
         var _loc35_:Boolean = false;
         var _loc36_:Boolean = false;
         var _loc37_:Boolean = false;
         var _loc38_:Number = NaN;
         var _loc39_:ChampionActionData = null;
         var _loc40_:Point = null;
         var _loc41_:Number = NaN;
         var _loc42_:String = null;
         this.previousX = this.x;
         this.previousY = this.y;
         var _loc2_:* = 0;
         while(_loc2_ < this.hitEffectArray.length)
         {
            if(this.hitEffectArray[_loc2_].expired == true)
            {
               this.hitEffectArray.splice(_loc2_,1);
               _loc2_--;
            }
            else
            {
               this.hitEffectArray[_loc2_].apply();
            }
            _loc2_++;
         }
         if(this.healthValue.real <= 0)
         {
            this.die();
            return;
         }
         var _loc3_:Number = Infinity;
         var _loc4_:Number = Infinity;
         _loc5_ = Math.floor((this.x + 1) / this.levelModel.brickSize);
         _loc6_ = Math.floor((this.x + this._championWidth - 1) / this.levelModel.brickSize);
         _loc7_ = Math.floor((this.y + 1) / this.levelModel.brickSize);
         _loc8_ = Math.floor((this.y + this._championHeight - 1) / this.levelModel.brickSize);
         var _loc9_:Number = Number(this._weapon.weaponData.$mobility);
         var _loc10_:Number = Number(this.bootsClass.$moveSpeed);
         var _loc11_:Number = 1;
         var _loc12_:Boolean = Boolean(this.levelModel.isInsideLevel(_loc5_,_loc7_ - 1)) && Boolean(this.levelModel.isInsideLevel(_loc6_,_loc7_ - 1));
         if(this.useSpriteSheet)
         {
            if(this._inputs.downPressed && !this.crouching_)
            {
               this._championHeight = 32;
               this.y += 50 - 32;
               this.crouching_ = true;
            }
            else if(!this._inputs.downPressed && this.crouching_ && (!_loc12_ || _loc12_ && ((!this.levelModel.brickArray[_loc5_][_loc7_ - 1].block || !this.levelModel.brickArray[_loc5_][_loc7_ - 1].block.collide[this.team]) && (!this.levelModel.brickArray[_loc6_][_loc7_ - 1].block || !this.levelModel.brickArray[_loc6_][_loc7_ - 1].block.collide[this.team]))))
            {
               this._championHeight = 50;
               this.y -= 50 - 32;
               this.crouching_ = false;
            }
         }
         if(this.crouching_)
         {
            _loc11_ = 0.6;
         }
         else
         {
            _loc11_ = 1;
         }
         _loc5_ = Math.floor((this.x + 1) / this.levelModel.brickSize);
         _loc6_ = Math.floor((this.x + this._championWidth - 1) / this.levelModel.brickSize);
         _loc7_ = Math.floor((this.y + 1) / this.levelModel.brickSize);
         _loc8_ = Math.floor((this.y + this._championHeight - 1) / this.levelModel.brickSize);
         this.hitboxRectangle.height = this._championHeight;
         this.inWater = false;
         _loc13_ = _loc5_;
         while(_loc13_ <= _loc6_)
         {
            _loc27_ = _loc7_;
            while(_loc27_ <= _loc8_)
            {
               if(_loc13_ >= 0 && _loc27_ >= 0 && _loc13_ < this.levelModel.levelWidth && _loc27_ < this.levelModel.levelHeight)
               {
                  if(Boolean(this.levelModel.brickArray[_loc13_][_loc27_].medium) && Boolean(this.levelModel.brickArray[_loc13_][_loc27_].medium.water) && !this.inWater)
                  {
                     this.inWater = true;
                     this._yVelocity -= this.levelModel.gravity;
                     this._xVelocity *= waterDragX;
                     this._yVelocity *= waterDragY;
                     break;
                  }
               }
               _loc27_++;
            }
            _loc13_++;
         }
         var _loc14_:Number = Math.sqrt(this._xVelocity * this._xVelocity + this._yVelocity * this._yVelocity);
         var _loc15_:Number = Math.min(_loc14_ / waterEntrySplashSpeed,1);
         var _loc16_:Number = Math.min(_loc14_ / waterExitSplashSpeed,1);
         if(this.inWater && parent.name == "champions")
         {
            parent.removeChild(this);
            dispatchEvent(new Event("changeToWater"));
            if(this.jetpackOn == true)
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.STOP_PARTICLE,1,this._jetpack.particles,new Point(this.x,this.y),"champion" + String(this._championID) + "jetpack"));
               dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,ParticleJetpackUnderwater,new Point(this.x,this.y),"champion" + String(this._championID) + "jetpackunderwater"));
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,SoundJetpackUnderwaterLoop,new Point(this.x,this.y),"champion" + String(this._championID) + "jetpack",true));
            }
            dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,SoundWaterSplashIn,new Point(this.x,this.y),"champion" + String(this._championID) + "watersplash",false,NaN,_loc15_));
         }
         else if(!this.inWater && parent.name == "championsBehind")
         {
            parent.removeChild(this);
            dispatchEvent(new Event("changeToNormal"));
            if(this.jetpackOn == true)
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.STOP_PARTICLE,1,ParticleJetpackUnderwater,new Point(this.x,this.y),"champion" + String(this._championID) + "jetpackunderwater"));
               dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,this._jetpack.particles,new Point(this.x,this.y),"champion" + String(this._championID) + "jetpack"));
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,SoundJetpackLoop,new Point(this.x,this.y),"champion" + String(this._championID) + "jetpack",true));
            }
            dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,SoundWaterSplashOut,new Point(this.x,this.y),"champion" + String(this._championID) + "watersplash",false,NaN,_loc16_));
         }
         if(this._inputs.leftPressed)
         {
            if(this._xVelocity > -this.maxRunSpeed * _loc9_ * _loc10_ * _loc11_)
            {
               this._xVelocity += Math.max(-this.runAcceleration,-this.maxRunSpeed * _loc9_ * _loc10_ * _loc11_ - this._xVelocity);
            }
            else if(this._xVelocity > 0)
            {
               this._xVelocity -= this.runAcceleration / 40;
            }
            else if(this._xVelocity < 0)
            {
               this._xVelocity += this.runAcceleration / 40;
            }
         }
         else if(this._inputs.rightPressed)
         {
            if(this._xVelocity < this.maxRunSpeed * _loc9_ * _loc10_ * _loc11_)
            {
               this._xVelocity += Math.min(this.runAcceleration,this.maxRunSpeed * _loc9_ * _loc10_ * _loc11_ - this._xVelocity);
            }
            else if(this._xVelocity > 0)
            {
               this._xVelocity -= this.runAcceleration / 40;
            }
            else if(this._xVelocity < 0)
            {
               this._xVelocity += this.runAcceleration / 40;
            }
         }
         else if(Math.abs(this._xVelocity) < this.runAcceleration)
         {
            this._xVelocity = 0;
         }
         else if(this._xVelocity > 0)
         {
            this._xVelocity -= this.runAcceleration;
         }
         else if(this._xVelocity < 0)
         {
            this._xVelocity += this.runAcceleration;
         }
         if(this._inputs.upPressed)
         {
            _loc13_ = _loc5_;
            while(_loc13_ <= _loc6_)
            {
               _loc28_ = Math.floor((this.y + this._championHeight) / this.levelModel.brickSize);
               if(_loc13_ >= 0 && _loc28_ >= 0 && _loc13_ < this.levelModel.levelWidth && _loc28_ < this.levelModel.levelHeight)
               {
                  if(this.isSolidForChampion(_loc13_,_loc28_))
                  {
                     this._yVelocity = this.jumpVelocity * this.bootsClass.$jumpHeight;
                     this.lastJumpTime = getTimer();
                  }
               }
               _loc13_++;
            }
            if(getTimer() > this.jetpackDelayAfterJumpMs + this.lastJumpTime)
            {
               if(this._jetpack.consumeFuel())
               {
                  if(this._yVelocity >= -this._jetpack.maxRiseSpeed)
                  {
                     this._yVelocity += -this._jetpack.thrust * _loc9_;
                  }
                  if(this.jetpackOn == false)
                  {
                     this.setJetpackEffects(true);
                  }
                  this.jetpackOn = true;
               }
               else
               {
                  if(this.jetpackOn == true)
                  {
                     this.setJetpackEffects(false);
                     dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,SoundBoosterExpires,new Point(this.x,this.y),"boosterexpires" + this._championID,false,NaN,0.5,true));
                  }
                  this.jetpackOn = false;
               }
            }
            else
            {
               this._jetpack.rechargeFuel();
            }
         }
         else
         {
            if(this.jetpackOn == true)
            {
               this.setJetpackEffects(false);
            }
            this.jetpackOn = false;
            this._jetpack.rechargeFuel();
         }
         var _loc17_:Boolean = false;
         _loc13_ = _loc5_;
         while(_loc13_ <= _loc6_)
         {
            _loc27_ = _loc7_;
            while(_loc27_ <= _loc8_)
            {
               if(_loc13_ >= 0 && _loc27_ >= 0 && _loc13_ < this.levelModel.levelWidth && _loc27_ < this.levelModel.levelHeight)
               {
                  if(Boolean(this.levelModel.brickArray[_loc13_][_loc27_].block) && Boolean(this.levelModel.brickArray[_loc13_][_loc27_].block.boostVector) && !_loc17_)
                  {
                     this._yVelocity += this.levelModel.brickArray[_loc13_][_loc27_].block.boostVector.y;
                     if(this._yVelocity < 8 * this.levelModel.brickArray[_loc13_][_loc27_].block.boostVector.y)
                     {
                        this._yVelocity = 8 * this.levelModel.brickArray[_loc13_][_loc27_].block.boostVector.y;
                     }
                     if(Math.abs(this._xVelocity) < 16)
                     {
                        this._xVelocity += this.levelModel.brickArray[_loc13_][_loc27_].block.boostVector.x;
                     }
                     _loc17_ = true;
                  }
               }
               _loc27_++;
            }
            _loc13_++;
         }
         if(this.wasOnBoostBlock == true && _loc17_ == false)
         {
         }
         this.wasOnBoostBlock = _loc17_;
         this._yVelocity += this.levelModel.gravity;
         this._xVelocity += this.pendingImpulse.x;
         this._yVelocity += this.pendingImpulse.y;
         this.pendingImpulse.x = 0;
         this.pendingImpulse.y = 0;
         if(this._xVelocity < 0)
         {
            _loc18_ = this.x;
         }
         else
         {
            _loc18_ = this.x + this._championWidth;
         }
         if(this._yVelocity < 0)
         {
            _loc19_ = this.y;
         }
         else
         {
            _loc19_ = this.y + this._championHeight;
         }
         var _loc20_:Number = 0;
         var _loc21_:Number = 0;
         _loc13_ = _loc5_;
         while(_loc13_ <= _loc6_)
         {
            if(this._yVelocity > 0)
            {
               _loc27_ = _loc7_;
               while(_loc27_ < Math.min(_loc7_ + this._maxSearchDistance,this.levelModel.levelHeight))
               {
                  if(_loc13_ >= 0 && _loc27_ >= 0 && _loc13_ < this.levelModel.levelWidth && _loc27_ < this.levelModel.levelHeight)
                  {
                     if(this.isSolidForChampion(_loc13_,_loc27_))
                     {
                        if(_loc27_ * this.levelModel.brickSize - _loc19_ < _loc4_)
                        {
                           _loc4_ = _loc27_ * this.levelModel.brickSize - _loc19_;
                        }
                     }
                  }
                  _loc27_++;
               }
            }
            else if(this._yVelocity < 0)
            {
               _loc27_ = _loc8_;
               while(_loc27_ >= Math.max(_loc8_ - this._maxSearchDistance,0))
               {
                  if(_loc13_ >= 0 && _loc27_ >= 0 && _loc13_ < this.levelModel.levelWidth && _loc27_ < this.levelModel.levelHeight)
                  {
                     if(this.isSolidForChampion(_loc13_,_loc27_))
                     {
                        if(Math.abs(_loc27_ * this.levelModel.brickSize + this.levelModel.brickSize - _loc19_) < Math.abs(_loc4_))
                        {
                           if((_loc13_ == 0 || !this.isSolidForChampion(_loc13_ - 1,_loc27_)) && this.x + this._championWidth < _loc13_ * this.levelModel.brickSize + this.levelModel.cornerTolerance && (_loc27_ + 1) * this.levelModel.brickSize > this.y + this._yVelocity && this._xVelocity <= 0)
                           {
                              _loc29_ = (_loc27_ + 1) * this.levelModel.brickSize - (this.y + this._yVelocity);
                              _loc29_ = _loc29_ / 2;
                              if(_loc29_ < this.levelModel.cornerTolerance)
                              {
                                 _loc30_ = this.x + this._championWidth - (this.levelModel.cornerTolerance - _loc29_ + _loc13_ * this.levelModel.brickSize);
                              }
                              else
                              {
                                 _loc30_ = this.x + this._championWidth - _loc13_ * this.levelModel.brickSize;
                              }
                              if(_loc30_ > 0)
                              {
                                 _loc20_ = -_loc30_;
                                 _loc3_ = _loc29_ * 2;
                              }
                           }
                           else if((_loc13_ == this.levelModel.levelWidth - 1 || !this.isSolidForChampion(_loc13_ + 1,_loc27_)) && this.x > (_loc13_ + 1) * this.levelModel.brickSize - this.levelModel.cornerTolerance && (_loc27_ + 1) * this.levelModel.brickSize > this.y + this._yVelocity && this._xVelocity >= 0)
                           {
                              _loc29_ = (_loc27_ + 1) * this.levelModel.brickSize - (this.y + this._yVelocity);
                              _loc29_ = _loc29_ / 2;
                              _loc30_ = this.x - ((_loc13_ + 1) * this.levelModel.brickSize - (this.levelModel.cornerTolerance - _loc29_));
                              if(_loc30_ < 0)
                              {
                                 _loc20_ = -_loc30_;
                                 _loc3_ = _loc29_ * 2;
                              }
                           }
                           else
                           {
                              _loc4_ = _loc27_ * this.levelModel.brickSize + this.levelModel.brickSize - _loc19_;
                           }
                        }
                     }
                  }
                  _loc27_--;
               }
            }
            _loc13_++;
         }
         _loc13_ = _loc7_;
         while(_loc13_ <= _loc8_)
         {
            if(this._xVelocity > 0)
            {
               _loc27_ = _loc5_;
               while(_loc27_ < Math.min(_loc5_ + this._maxSearchDistance,this.levelModel.levelWidth))
               {
                  if(_loc13_ >= 0 && _loc27_ >= 0 && _loc13_ < this.levelModel.levelHeight && _loc27_ < this.levelModel.levelWidth)
                  {
                     if(this.isSolidForChampion(_loc27_,_loc13_))
                     {
                        if(Math.abs(_loc27_ * this.levelModel.brickSize - _loc18_) < Math.abs(_loc3_))
                        {
                           if(_loc13_ + 1 < this.levelModel.levelHeight && _loc27_ > 0 && !this.isSolidForChampion(_loc27_ - 1,_loc13_) && !this.isSolidForChampion(_loc27_,_loc13_ + 1) && this.y > (_loc13_ + 1) * this.levelModel.brickSize - this.levelModel.cornerTolerance && _loc27_ * this.levelModel.brickSize < this.x + this._championWidth + this._xVelocity)
                           {
                              _loc29_ = (_loc13_ + 1) * this.levelModel.brickSize - (this.y + this._yVelocity);
                              if(_loc29_ > 0)
                              {
                                 _loc21_ = _loc29_;
                                 _loc4_ = _loc29_;
                              }
                           }
                           else
                           {
                              _loc3_ = _loc27_ * this.levelModel.brickSize - _loc18_;
                           }
                        }
                     }
                  }
                  _loc27_++;
               }
            }
            else if(this._xVelocity < 0)
            {
               _loc27_ = _loc6_;
               while(_loc27_ >= Math.max(_loc6_ - this._maxSearchDistance,0))
               {
                  if(_loc13_ >= 0 && _loc27_ >= 0 && _loc13_ < this.levelModel.levelHeight && _loc27_ < this.levelModel.levelWidth)
                  {
                     if(this.isSolidForChampion(_loc27_,_loc13_))
                     {
                        if(Math.abs(_loc27_ * this.levelModel.brickSize + this.levelModel.brickSize - _loc18_) < Math.abs(_loc3_))
                        {
                           if(_loc27_ + 1 < this.levelModel.levelWidth && _loc13_ + 1 < this.levelModel.levelHeight && !this.isSolidForChampion(_loc27_ + 1,_loc13_) && !this.isSolidForChampion(_loc27_,_loc13_ + 1) && this.y > (_loc13_ + 1) * this.levelModel.brickSize - this.levelModel.cornerTolerance && (_loc27_ + 1) * this.levelModel.brickSize > this.x + this._xVelocity)
                           {
                              _loc29_ = (_loc13_ + 1) * this.levelModel.brickSize - (this.y + this._yVelocity);
                              if(_loc29_ > 0)
                              {
                                 _loc21_ = _loc29_;
                                 _loc4_ = _loc29_;
                              }
                           }
                           else
                           {
                              _loc3_ = _loc27_ * this.levelModel.brickSize + this.levelModel.brickSize - _loc18_;
                           }
                        }
                     }
                  }
                  _loc27_--;
               }
            }
            _loc13_++;
         }
         if(Math.abs(_loc4_) < Math.abs(this._yVelocity))
         {
            this.y += _loc4_;
            if(GameSession.localPlayerIndex == 0 && this._yVelocity > 23)
            {
               _loc31_ = Math.round(4 * (this._yVelocity - 22) * this.bootsClass.$fallDamage);
               dispatchEvent(new FallEvent(FallEvent.FALL_DAMAGE,this._championID,_loc31_));
            }
            if(this._yVelocity > 2)
            {
               _loc28_ = Math.floor((this.y + this._championHeight) / this.levelModel.brickSize);
               if(_loc5_ >= 0 && _loc28_ < this.levelModel.levelHeight && Boolean(this.levelModel.brickArray[_loc5_][_loc28_].block))
               {
                  this.playFootstepSound(this.levelModel.brickArray[_loc5_][_loc28_].block.type);
               }
               else if(_loc6_ < this.levelModel.levelWidth && _loc28_ < this.levelModel.levelHeight && Boolean(this.levelModel.brickArray[_loc6_][_loc28_].block))
               {
                  this.playFootstepSound(this.levelModel.brickArray[_loc6_][_loc28_].block.type);
               }
            }
            this._yVelocity = 0;
         }
         else
         {
            this.y += this._yVelocity;
         }
         if(Math.abs(_loc3_) < Math.abs(this._xVelocity))
         {
            this.x += _loc3_;
            this._xVelocity = 0;
         }
         else
         {
            this.x += this._xVelocity;
         }
         this.x += _loc20_;
         this.y += _loc21_;
         this.recordPositionHistory();
         if(Math.atan2(this._inputs.mousePosition.y - this.y,this._inputs.mousePosition.x - this.x) * (180 / Math.PI) > -90 && Math.atan2(this._inputs.mousePosition.y - this.y,this._inputs.mousePosition.x - this.x) * (180 / Math.PI) < 90)
         {
            this.facingDirection = "right";
            this._weapon.x = weaponOffsetX;
            this.avatarGraphic.faceRight(this._championWidth);
            if(this.spriteAnimator)
            {
               this.spriteAnimator.faceRight();
            }
            if(this.usesTimerPhysics)
            {
               this.avatarGraphic.x = this.renderPosition.x - this.x;
            }
            else
            {
               this.avatarGraphic.x = 0;
               this.avatarGraphic.y = 0;
            }
         }
         else
         {
            this.facingDirection = "left";
            this._weapon.x = this._championWidth - weaponOffsetX;
            this.avatarGraphic.faceLeft(this._championWidth);
            if(this.spriteAnimator)
            {
               this.spriteAnimator.faceLeft();
            }
            if(this.usesTimerPhysics)
            {
               this.avatarGraphic.x = this.renderPosition.x - this.x + this._championWidth + 700;
            }
            else
            {
               this.avatarGraphic.x = 0;
               this.avatarGraphic.y = 0;
            }
         }
         if(this._inputs.leftPressed || this._inputs.rightPressed)
         {
            _loc32_ = false;
            _loc13_ = _loc5_;
            while(_loc13_ <= _loc6_)
            {
               _loc28_ = Math.floor((this.y + this._championHeight) / this.levelModel.brickSize);
               if(_loc13_ >= 0 && _loc28_ >= 0 && _loc13_ < this.levelModel.levelWidth && _loc28_ < this.levelModel.levelHeight)
               {
                  if(this.isSolidForChampion(_loc13_,_loc28_))
                  {
                     this.playFootstepSound(this.levelModel.brickArray[_loc13_][_loc28_].block.type);
                     this.updateRunAnimation(true);
                     _loc32_ = true;
                  }
               }
               _loc13_++;
            }
            if(!_loc32_)
            {
               this.updateRunAnimation(false);
            }
         }
         else
         {
            this.updateRunAnimation(false);
         }
         if(this.jetpackOn)
         {
            dispatchEvent(new SoundEvent(SoundEvent.MOVE_SOUND,null,new Point(this.x,this.y),"champion" + String(this._championID) + "jetpack"));
            if(this.inWater)
            {
               _loc33_ = "champion" + String(this._championID) + "jetpackunderwater";
            }
            else
            {
               _loc33_ = "champion" + String(this._championID) + "jetpack";
            }
            if(this.facingDirection == "right")
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.MOVE_PARTICLE,1,null,new Point(this.x + 2,this.y + 20),_loc33_));
            }
            else
            {
               dispatchEvent(new ParticleEvent(ParticleEvent.MOVE_PARTICLE,1,null,new Point(this.x + 15,this.y + 20),_loc33_));
            }
         }
         var _loc22_:Boolean = false;
         if(Boolean(_loc5_ >= 0 && _loc5_ < this.levelModel.levelWidth && _loc7_ >= 0 && _loc7_ < this.levelModel.levelHeight) && Boolean(this.levelModel.brickArray[_loc5_][_loc7_].block) && Boolean(this.levelModel.brickArray[_loc5_][_loc7_].block.denyFiring) || Boolean(_loc5_ >= 0 && _loc5_ < this.levelModel.levelWidth && _loc8_ >= 0 && _loc8_ < this.levelModel.levelHeight) && Boolean(this.levelModel.brickArray[_loc5_][_loc8_].block) && Boolean(this.levelModel.brickArray[_loc5_][_loc8_].block.denyFiring) || Boolean(_loc6_ >= 0 && _loc6_ < this.levelModel.levelWidth && _loc7_ >= 0 && _loc7_ < this.levelModel.levelHeight) && Boolean(this.levelModel.brickArray[_loc6_][_loc7_].block) && Boolean(this.levelModel.brickArray[_loc6_][_loc7_].block.denyFiring) || Boolean(_loc6_ >= 0 && _loc6_ < this.levelModel.levelWidth && _loc8_ >= 0 && _loc8_ < this.levelModel.levelHeight) && Boolean(this.levelModel.brickArray[_loc6_][_loc8_].block) && Boolean(this.levelModel.brickArray[_loc6_][_loc8_].block.denyFiring))
         {
            _loc22_ = true;
         }
         var _loc23_:Boolean = this._weapon.canReload();
         var _loc24_:Object = this._weapon.stepFrame(_loc22_);
         var _loc25_:Boolean = Boolean(_loc24_.firedInCurrentStep);
         var _loc26_:Number = Number(_loc24_.fireIDOfShot);
         if(_loc25_)
         {
            _loc34_ = new Point();
            _loc34_.x = Math.cos(this._weapon.weaponAngle - Math.PI) * this._weapon.weaponData.$cameraImpulse;
            _loc34_.y = Math.sin(this._weapon.weaponAngle - Math.PI) * this._weapon.weaponData.$cameraImpulse;
            dispatchEvent(new ImpulseEvent(ImpulseEvent.IMPULSE_FIRED,_loc34_));
         }
         if(this._championID == GameSession.localPlayerIndex)
         {
            if(this.shouldSendActions(_loc25_) == true)
            {
               _loc35_ = false;
               _loc36_ = false;
               if(_loc25_ && !this._weapon.continuous || _loc25_ && !this.continuousFireStartSent && this._weapon.continuous)
               {
                  _loc35_ = true;
                  this.continuousFireStartSent = true;
               }
               if(!this._inputs.firePressed)
               {
                  this.continuousFireStartSent = false;
                  if(Boolean(this.lastSentInputs) && this.lastSentInputs.firePressed)
                  {
                     _loc36_ = true;
                  }
               }
               _loc37_ = false;
               if(this._inputs.changeWeaponPressed && !this.lastSentInputs.changeWeaponPressed && this._weapon.currentlyReloading == false)
               {
                  _loc37_ = true;
                  _loc38_ = this.cycleWeaponSlot();
                  dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,changeWeaponSound,new Point(this.x,this.y)));
               }
               _loc39_ = new ChampionActionData();
               _loc39_.upPressed = this._inputs.upPressed;
               _loc39_.downPressed = this._inputs.downPressed;
               _loc39_.leftPressed = this._inputs.leftPressed;
               _loc39_.rightPressed = this._inputs.rightPressed;
               if(this._inputs.reloadPressed && _loc23_)
               {
                  _loc39_.reloadTriggered = true;
               }
               else
               {
                  _loc39_.reloadTriggered = false;
               }
               _loc39_.weaponSwapped = _loc37_;
               if(_loc37_)
               {
                  _loc39_.newWeaponSlot = _loc38_;
               }
               _loc39_.aimMouseX = this._inputs.mousePosition.x;
               _loc39_.aimMouseY = this._inputs.mousePosition.y;
               if(_loc35_)
               {
                  _loc39_.fireStart = true;
               }
               else
               {
                  _loc39_.fireStart = false;
               }
               _loc39_.aimAngle = this._weapon.weaponAngle;
               _loc39_.shotFireID = _loc26_;
               if(_loc36_)
               {
                  _loc39_.fireReleased = true;
               }
               else
               {
                  _loc39_.fireReleased = false;
               }
               _loc39_.championX = this.x;
               _loc39_.championY = this.y;
               _loc39_.championXVelocity = this._xVelocity;
               _loc39_.championYVelocity = this._yVelocity;
               _loc39_.championTimeSinceLastJump = getTimer() - this.lastJumpTime;
               _loc39_.crouching = this.crouching_;
               GameSession.networkEngine.sendStream.send("recvChampionActions",this._championID,_loc39_);
               if(!this.lastSentInputs)
               {
                  this.lastSentInputs = new PlayerInputs();
               }
            }
            this.lastSentInputs.copyFrom(this._inputs);
         }
         if(this.championID == GameSession.localPlayerIndex)
         {
            if(Boolean(_loc5_ < this.levelModel.levelWidth && _loc5_ >= 0 && _loc8_ < this.levelModel.levelHeight && _loc8_ >= 0) && Boolean(this.levelModel.brickArray[_loc5_][_loc8_].scenery) && this.levelModel.brickArray[_loc5_][_loc8_].scenery.type == 11)
            {
               _loc40_ = new Point(_loc5_,_loc8_);
               _loc41_ = _loc5_;
               if(this.signpostStandStartTime == Infinity)
               {
                  this.signpostStandStartTime = getTimer();
               }
            }
            if(Boolean(_loc6_ < this.levelModel.levelWidth && _loc6_ > 0 && _loc8_ < this.levelModel.levelHeight && _loc8_ > 0) && Boolean(this.levelModel.brickArray[_loc6_][_loc8_].scenery) && this.levelModel.brickArray[_loc6_][_loc8_].scenery.type == 11)
            {
               _loc40_ = new Point(_loc6_,_loc8_);
               _loc41_ = _loc6_;
               if(this.signpostStandStartTime == Infinity)
               {
                  this.signpostStandStartTime = getTimer();
               }
            }
            if(Boolean(this.currentSignpostCell) && (!_loc40_ || _loc40_.x != this.currentSignpostCell.x || _loc40_.y != this.currentSignpostCell.y))
            {
               if(this.signpostStandStartTime == -1)
               {
                  dispatchEvent(new SignpostEvent(SignpostEvent.HIDE_SIGNPOST,null));
               }
               this.signpostStandStartTime = Infinity;
            }
            else if(this.signpostStandStartTime + this.signpostReadDelayMs < getTimer() && this.signpostStandStartTime != -1)
            {
               _loc13_ = 0;
               while(_loc13_ < this.levelModel.minimalSignpostList.length)
               {
                  if(this.levelModel.minimalSignpostList[_loc13_].x == _loc41_ && this.levelModel.minimalSignpostList[_loc13_].y == _loc8_)
                  {
                     _loc42_ = this.levelModel.minimalSignpostList[_loc13_].text;
                     break;
                  }
                  _loc13_++;
               }
               dispatchEvent(new SignpostEvent(SignpostEvent.SHOW_SIGNPOST,new Point(_loc41_,_loc8_),_loc42_));
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,SoundSignpostRead,new Point(this.x,this.y)));
               this.signpostStandStartTime = -1;
            }
            if(_loc40_)
            {
               this.currentSignpostCell = new Point(_loc40_.x,_loc40_.y);
            }
            else
            {
               this.currentSignpostCell = null;
            }
         }
         if(GameSession.localPlayerIndex == 0)
         {
            this.checkFellOutOfLevel();
         }
         if(this.lastActionsFrame == PhysicsTicker.frameCount)
         {
            this.recordPositionHistory();
         }
         this.checkFlagTouches();
         if(getTimer() > this.lastPhysicsModeCheck + this.physicsModeCheckIntervalMs)
         {
            this.lastPhysicsModeCheck = getTimer();
            if(FpsCounter.currentFps < 33)
            {
               this.setTimerPhysics(true);
            }
            else
            {
               this.setTimerPhysics(false);
            }
         }
      }
      
      private function isSolidForChampion(param1:Number, param2:Number) : Boolean
      {
         if(param1 < 0 || param2 < 0 || param1 >= this.levelModel.levelWidth || param2 >= this.levelModel.levelHeight)
         {
            return false;
         }
         if(Boolean(this.levelModel.brickArray[param1][param2].block) && Boolean(this.levelModel.brickArray[param1][param2].block.health > 0) && (Boolean(this.levelModel.brickArray[param1][param2].block.collide[this._team]) || Boolean(this._carryingFlag) && Boolean(this.levelModel.brickArray[param1][param2].block.denyFlagCarrier)))
         {
            return true;
         }
         return false;
      }
      
      private function onGraphicsFrame(param1:Event) : *
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         if(Boolean(this.previousX) && Boolean(this.previousY))
         {
            this.renderPosition = new Point();
            this.renderPosition.x = this.x * PhysicsTicker.alpha + this.previousX * (1 - PhysicsTicker.alpha);
            this.renderPosition.y = this.y * PhysicsTicker.alpha + this.previousY * (1 - PhysicsTicker.alpha);
            _loc2_ = this.x - this.renderPosition.x;
            _loc3_ = this.y - this.renderPosition.y;
            if(this.facingDirection == "left")
            {
               this.avatarGraphic.x = -_loc2_;
            }
            else
            {
               this.avatarGraphic.x = -_loc2_;
            }
            this.avatarGraphic.y = -_loc3_;
            this._nameLabel.x = this.championWidth / 2 - _loc2_;
            this._nameLabel.y = -15 - _loc3_;
            this.lastRenderX = this.renderPosition.x;
         }
      }
      
      private function shouldSendActions(param1:Boolean) : Boolean
      {
         if(!this._inputs.equalsInputs(this.lastSentInputs) && !(this._inputs.onlyFireJustPressed(this.lastSentInputs) && !this._weapon.continuous) || param1 == true && !this._weapon.continuous || this._weapon.continuous && this._inputs.firePressed && getTimer() > this.lastContinuousSendTime + CONTINUOUS_FIRE_RESEND_MS)
         {
            return true;
         }
         return false;
      }
      
      private function updateRunAnimation(param1:Boolean) : *
      {
         var _loc2_:Boolean = false;
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         var _loc5_:* = undefined;
         var _loc6_:* = undefined;
         var _loc7_:* = undefined;
         var _loc8_:Number = NaN;
         _loc2_ = false;
         if(this.spriteAnimator)
         {
            _loc3_ = Math.floor((this.x + 1) / this.levelModel.brickSize);
            _loc4_ = Math.floor((this.x + this._championWidth - 1) / this.levelModel.brickSize);
            _loc5_ = Math.floor((this.y + 1) / this.levelModel.brickSize);
            _loc6_ = Math.floor((this.y + this._championHeight - 1) / this.levelModel.brickSize);
            _loc2_ = false;
            _loc7_ = _loc3_;
            while(_loc7_ <= _loc4_)
            {
               _loc8_ = Math.floor((this.y + this._championHeight) / this.levelModel.brickSize);
               if(_loc7_ >= 0 && _loc8_ >= 0 && _loc7_ < this.levelModel.levelWidth && _loc8_ < this.levelModel.levelHeight)
               {
                  if(this.isSolidForChampion(_loc7_,_loc8_))
                  {
                     _loc2_ = true;
                     break;
                  }
               }
               _loc7_++;
            }
         }
         if(param1)
         {
            if(this._inputs.rightPressed && this.facingDirection == "right" || this._inputs.leftPressed && this.facingDirection == "left")
            {
               this.avatarGraphic.stepWalkForward();
               if(this.spriteAnimator)
               {
                  this.spriteAnimator.direction = SpriteSheetAnimation.DIRECTION_FORWARDS;
               }
            }
            else
            {
               this.avatarGraphic.stepWalkBackward();
               if(this.spriteAnimator)
               {
                  this.spriteAnimator.direction = SpriteSheetAnimation.DIRECTION_BACKWARDS;
               }
            }
            if(Boolean(this.spriteAnimator) && _loc2_)
            {
               if(this.crouching_)
               {
                  this.spriteAnimator.state = SpriteSheetAnimation.STATE_CROUCHING;
               }
               else
               {
                  this.spriteAnimator.state = SpriteSheetAnimation.STATE_RUNNING;
               }
            }
         }
         else
         {
            this.avatarGraphic.stand();
            if(Boolean(this.spriteAnimator) && _loc2_)
            {
               if(this.crouching_)
               {
                  this.spriteAnimator.state = SpriteSheetAnimation.STATE_CROUCHING_IDLE;
               }
               else
               {
                  this.spriteAnimator.state = SpriteSheetAnimation.STATE_IDLE;
               }
            }
         }
         if(Boolean(this.spriteAnimator) && Boolean(!_loc2_) && !this.crouching_)
         {
            this.spriteAnimator.state = SpriteSheetAnimation.STATE_MID_AIR;
         }
         else if(Boolean(this.spriteAnimator) && Boolean(!_loc2_) && this.crouching_)
         {
            this.spriteAnimator.state = SpriteSheetAnimation.STATE_CROUCHING_IDLE;
         }
      }
      
      private function checkFellOutOfLevel() : *
      {
         if(this.y > (this.levelModel.levelHeight + 3) * this.levelModel.brickSize)
         {
            dispatchEvent(new FallEvent(FallEvent.FALLEN_OFF_BOTTOM,this._championID,500));
         }
      }
      
      private function recordPositionHistory() : *
      {
         var _loc1_:* = this.positionHistory.length - 1;
         while(_loc1_ > 0)
         {
            if(this.positionHistory[_loc1_ - 1])
            {
               this.positionHistory[_loc1_] = this.positionHistory[_loc1_ - 1];
            }
            _loc1_--;
         }
         var _loc2_:Object = new Object();
         _loc2_.x = this.x;
         _loc2_.y = this.y;
         _loc2_.time = getTimer();
         this.positionHistory[0] = _loc2_;
      }
      
      private function checkFlagTouches() : *
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc6_:* = undefined;
         var _loc7_:* = undefined;
         var _loc8_:Boolean = false;
         var _loc9_:* = undefined;
         var _loc10_:* = undefined;
         var _loc11_:* = undefined;
         if(this.team == 0)
         {
            return;
         }
         _loc1_ = Math.floor((this.x + 1) / this.levelModel.brickSize);
         _loc2_ = Math.floor((this.x + this._championWidth - 1) / this.levelModel.brickSize);
         _loc3_ = Math.floor((this.y + 1) / this.levelModel.brickSize);
         _loc4_ = Math.floor((this.y + this._championHeight - 1) / this.levelModel.brickSize);
         var _loc5_:* = _loc1_;
         while(_loc5_ <= _loc2_)
         {
            _loc6_ = _loc3_;
            while(_loc6_ <= _loc4_)
            {
               _loc7_ = 1;
               while(_loc7_ < this.levelModel.flagBaseLocationArray.length)
               {
                  if(Boolean(this.levelModel.flagBaseLocationArray[_loc7_]) && Boolean(this.levelModel.flagBaseLocationArray[_loc7_].x == _loc5_) && this.levelModel.flagBaseLocationArray[_loc7_].y == _loc6_)
                  {
                     _loc8_ = false;
                     _loc9_ = _loc1_;
                     while(_loc9_ <= _loc2_)
                     {
                        _loc10_ = _loc3_;
                        while(_loc10_ <= _loc4_)
                        {
                           _loc11_ = 1;
                           while(_loc11_ < this.levelModel.flagBaseLocationArray.length)
                           {
                              if(_loc11_ != _loc7_)
                              {
                                 if(Boolean(this.levelModel.flagBaseLocationArray[_loc11_]) && Boolean(this.levelModel.flagBaseLocationArray[_loc11_].x == _loc9_) && this.levelModel.flagBaseLocationArray[_loc11_].y == _loc10_)
                                 {
                                    _loc8_ = true;
                                 }
                              }
                              _loc11_++;
                           }
                           _loc10_++;
                        }
                        _loc9_++;
                     }
                     if(!_loc8_)
                     {
                        dispatchEvent(new FlagEvent(FlagEvent.BASE_TOUCHED,this.championID,this.team,_loc7_,GameSession.players[this._championID].userName));
                     }
                  }
                  if(Boolean(this.levelModel.flagLocationArray[_loc7_]) && Boolean(this.levelModel.flagLocationArray[_loc7_].x == _loc5_) && this.levelModel.flagLocationArray[_loc7_].y == _loc6_)
                  {
                     dispatchEvent(new FlagEvent(FlagEvent.FLAG_TOUCHED,this.championID,this.team,_loc7_,GameSession.players[this._championID].userName));
                  }
                  _loc7_++;
               }
               _loc6_++;
            }
            _loc5_++;
         }
      }
      
      public function getBlockBelowChampion() : Point
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc6_:Point = null;
         var _loc8_:* = undefined;
         _loc1_ = Math.floor((this.x + 1) / this.levelModel.brickSize);
         _loc2_ = Math.floor((this.x + this._championWidth - 1) / this.levelModel.brickSize);
         _loc3_ = Math.floor((this.y + 1) / this.levelModel.brickSize);
         _loc4_ = Math.floor((this.y + this._championHeight - 1) / this.levelModel.brickSize);
         var _loc5_:Number = Infinity;
         var _loc7_:* = _loc1_;
         while(_loc7_ <= _loc2_)
         {
            _loc8_ = _loc3_;
            while(_loc8_ < this.levelModel.levelHeight)
            {
               if(_loc7_ >= 0 && _loc8_ >= 1 && _loc7_ < this.levelModel.levelWidth && _loc8_ < this.levelModel.levelHeight)
               {
                  if(this.isSolidForChampion(_loc7_,_loc8_))
                  {
                     if(_loc8_ - _loc3_ < _loc5_)
                     {
                        _loc5_ = _loc8_ - _loc3_;
                        _loc6_ = new Point(_loc7_,_loc8_ - 1);
                     }
                  }
               }
               _loc8_++;
            }
            _loc7_++;
         }
         return _loc6_;
      }
      
      public function getXLoXHiYLoYHi() : Array
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         _loc1_ = Math.floor((this.x + 1) / this.levelModel.brickSize);
         _loc2_ = Math.floor((this.x + this._championWidth - 1) / this.levelModel.brickSize);
         _loc3_ = Math.floor((this.y + 1) / this.levelModel.brickSize);
         _loc4_ = Math.floor((this.y + this._championHeight - 1) / this.levelModel.brickSize);
         return [_loc1_,_loc2_,_loc3_,_loc4_];
      }
      
      public function rewindPosition(param1:Number) : *
      {
         var _loc3_:Number = NaN;
         var _loc5_:Number = NaN;
         this.preRewindPosition = new Point(this.x,this.y);
         var _loc2_:Number = getTimer() - param1;
         var _loc4_:Number = Infinity;
         var _loc6_:* = 0;
         while(_loc6_ < this.positionHistory.length)
         {
            if(this.positionHistory[_loc6_])
            {
               _loc5_ = Math.abs(this.positionHistory[_loc6_].time - _loc2_);
               if(_loc5_ < _loc4_)
               {
                  _loc3_ = _loc6_;
                  _loc4_ = _loc5_;
               }
            }
            _loc6_++;
         }
         this.x = this.positionHistory[_loc3_].x;
         this.y = this.positionHistory[_loc3_].y;
      }
      
      public function restorePosition() : *
      {
         this.x = this.preRewindPosition.x;
         this.y = this.preRewindPosition.y;
      }
      
      public function recvActions(param1:ChampionActionData) : *
      {
         this.x = param1.championX;
         this.y = param1.championY;
         this._xVelocity = param1.championXVelocity;
         this._yVelocity = param1.championYVelocity;
         this.lastJumpTime = getTimer() - param1.championTimeSinceLastJump;
         if(param1.reloadTriggered)
         {
            this._weapon.startReload();
         }
         if(param1.fireStart)
         {
            this._projectileCounter = param1.shotFireID;
         }
         if(param1.weaponSwapped)
         {
            this.newSwapWeapon(param1.newWeaponSlot);
         }
         if(this.useSpriteSheet)
         {
            if(param1.crouching && !this.crouching_)
            {
               this._championHeight = 32;
               this.crouching_ = true;
            }
            else if(!param1.crouching && this.crouching_)
            {
               this._championHeight = 50;
               this.crouching_ = false;
            }
         }
         this.lastActionsFrame = PhysicsTicker.frameCount;
      }
      
      private function playFootstepSound(param1:Number) : *
      {
         if(this.lastFootstepTime + this.footstepIntervalMs < getTimer())
         {
            this.lastFootstepTime = getTimer();
            if(param1 == 1 || param1 == 2 || param1 == 3 || param1 == 8)
            {
               if(++this.grassFootstepIndex > 3)
               {
                  this.grassFootstepIndex = 0;
               }
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,this.grassFootstepSounds[this.grassFootstepIndex],new Point(this.x,this.y)));
            }
            else if(param1 == 4)
            {
               if(++this.woodFootstepIndex > 1)
               {
                  this.woodFootstepIndex = 0;
               }
               dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,this.woodFootstepSounds[this.woodFootstepIndex],new Point(this.x,this.y)));
            }
         }
      }
      
      public function die() : *
      {
         var _loc2_:Class = null;
         var _loc3_:Point = null;
         var _loc4_:Number = NaN;
         var _loc1_:Number = -1;
         var _loc5_:* = 0;
         while(_loc5_ < this.hitEffectArray.length)
         {
            if(this.hitEffectArray[_loc5_].effectName == "health")
            {
               _loc1_ = Number(this.hitEffectArray[_loc5_].shooterID);
               _loc2_ = this.hitEffectArray[_loc5_].shooterWeaponType;
               _loc3_ = this.hitEffectArray[_loc5_].vector;
               _loc4_ = Number(this.hitEffectArray[_loc5_].shooterTeam);
               break;
            }
            _loc5_++;
         }
         if(_loc1_ == -1)
         {
            throw new Error("No hit effect found that causes damage!");
         }
         if(_loc1_ == -99)
         {
            if(this.lastAttackerID != -1 && this.lastAttackTime > getTimer() - killCreditWindowMs)
            {
               _loc1_ = this.lastAttackerID;
            }
         }
         this.hasDied = true;
         dispatchEvent(new ChampionDiedEvent(ChampionDiedEvent.CHAMPION_DIED,_loc1_,_loc2_,_loc3_,_loc4_,true));
      }
      
      private function setJetpackEffects(param1:Boolean) : *
      {
         var _loc2_:Class = null;
         var _loc3_:Class = null;
         var _loc4_:String = null;
         if(this.inWater)
         {
            _loc2_ = SoundJetpackUnderwaterLoop;
            _loc3_ = ParticleJetpackUnderwater;
            _loc4_ = "champion" + String(this._championID) + "jetpackunderwater";
         }
         else
         {
            _loc2_ = SoundJetpackLoop;
            _loc3_ = this._jetpack.particles;
            _loc4_ = "champion" + String(this._championID) + "jetpack";
         }
         if(param1)
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,1,_loc3_,new Point(this.x,this.y),_loc4_));
            dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,_loc2_,new Point(this.x,this.y),"champion" + String(this._championID) + "jetpack",true));
         }
         else
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.STOP_PARTICLE,1,_loc3_,new Point(this.x,this.y),_loc4_));
            dispatchEvent(new SoundEvent(SoundEvent.STOP_SOUND,null,null,"champion" + String(this._championID) + "jetpack"));
         }
      }
      
      private function updateCarriedFlagGraphic(param1:Number) : *
      {
         if(Boolean(param1) && !this.carriedFlagBitmap)
         {
            if(param1 == 1)
            {
               this.carriedFlagBitmap = new Bitmap(new gp1_f_1());
            }
            else if(param1 == 2)
            {
               this.carriedFlagBitmap = new Bitmap(new gp1_f_2());
            }
            addChild(this.carriedFlagBitmap);
         }
         else if(!param1 && Boolean(this.carriedFlagBitmap))
         {
            removeChild(this.carriedFlagBitmap);
            this.carriedFlagBitmap = null;
         }
      }
      
      public function addVelocityClamped(param1:Point) : *
      {
         this._xVelocity += param1.x;
         this._yVelocity += param1.y;
         if(this._xVelocity > this.maxRunSpeed)
         {
            this._xVelocity = this.maxRunSpeed;
         }
         else if(this._xVelocity < -this.maxRunSpeed)
         {
            this._xVelocity = -this.maxRunSpeed;
         }
      }
      
      public function replaceWeaponInSlot(param1:Number, param2:Class) : *
      {
         if(param1 == this._weaponSlotActive)
         {
            removeChild(this._weapon);
            this._weaponArray[param1].destroy();
            this._weaponArray[param1] = new Weapon(param2,this._championID,this._inputs,this.useSpriteSheet);
            this._weapon = this._weaponArray[this._weaponSlotActive];
            addChild(this._weapon);
            this._weapon.y = weaponOffsetY;
            this._weapon.x = weaponOffsetX;
            this.setChildIndex(this._weapon,0);
            this.continuousFireStartSent = false;
         }
         else
         {
            this._weaponArray[param1].destroy();
            this._weaponArray[param1] = new Weapon(param2,this._championID,this._inputs,this.useSpriteSheet);
         }
      }
      
      public function replaceJetpack(param1:Class) : *
      {
         this._jetpack = new param1();
      }
      
      public function replaceBoots(param1:Class) : *
      {
         this.bootsClass = param1;
      }
      
      public function changeName(param1:String) : *
      {
         this._nameLabel.textbox.text = param1;
      }
      
      public function changeLighting(param1:Number) : *
      {
         this.avatarGraphic.changeLighting(param1);
      }
      
      public function registerAttacker(param1:Number) : *
      {
         this.lastAttackerID = param1;
         this.lastAttackTime = getTimer();
      }
      
      public function updateRankText(param1:String) : *
      {
         this.rankText = param1;
      }
      
      public function set health(param1:Number) : *
      {
         this.healthValue.real = param1;
         if(this.healthValue.real < 0)
         {
         }
      }
      
      public function get health() : Number
      {
         return this.healthValue.real;
      }
      
      public function get maxHealth() : Number
      {
         return this.maxHealthValue.real;
      }
      
      public function get championHeight() : Number
      {
         return this._championHeight;
      }
      
      public function get championWidth() : Number
      {
         return this._championWidth;
      }
      
      public function get championID() : Number
      {
         return this._championID;
      }
      
      public function get facing() : String
      {
         return this.facingDirection;
      }
      
      public function get weapon() : Weapon
      {
         return this._weapon;
      }
      
      public function get weaponArray() : Array
      {
         return this._weaponArray;
      }
      
      public function get jetpack() : Jetpack
      {
         return this._jetpack;
      }
      
      public function get projectileCounter() : Number
      {
         if(++this._projectileCounter == 1000)
         {
            this._projectileCounter = 0;
         }
         return this._projectileCounter;
      }
      
      public function get projectileCounterWithoutIncreasing() : Number
      {
         return this._projectileCounter;
      }
      
      public function get nameLabel() : ChampionNameLabel
      {
         return this._nameLabel;
      }
      
      public function get team() : Number
      {
         return this._team;
      }
      
      public function set carryingFlag(param1:Number) : *
      {
         this._carryingFlag = param1;
         this.updateCarriedFlagGraphic(this._carryingFlag);
      }
      
      public function get carryingFlag() : Number
      {
         return this._carryingFlag;
      }
      
      public function get xVelocity() : Number
      {
         return this._xVelocity;
      }
      
      public function get yVelocity() : Number
      {
         return this._yVelocity;
      }
      
      public function applyImpulse(param1:Point) : *
      {
         this.pendingImpulse.x += param1.x;
         this.pendingImpulse.y += param1.y;
      }
      
      public function get interpolatedPosition() : Point
      {
         return this.renderPosition;
      }
      
      public function get weaponSlotActive() : Number
      {
         return this._weaponSlotActive;
      }
   }
}

