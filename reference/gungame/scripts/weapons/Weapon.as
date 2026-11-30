// Readable reference copy - original obfuscated name: weapons.Weapon
package weapons
{
   import events.*;
   import flash.display.Bitmap;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.utils.getTimer;
   
   public class Weapon extends Sprite
   {
      
      public static var WEAPON_ICON_SCALE:Number = 0.5;
      
      protected var weaponHolder:Sprite;
      
      public var weaponAngle:Number = 1.5707963267948966;
      
      protected var _shooterID:Number;
      
      protected var _inputs:PlayerInputs;
      
      protected var lastFireTime:Number = 0;
      
      protected var triggerIdle:Boolean;
      
      protected var firePressedLastStep:Boolean;
      
      protected var _ammoRemainingInMag:ProtectedNumberLight = new ProtectedNumberLight();
      
      protected var unusedWeaponInfinity:Number = Infinity;
      
      protected var _currentlyReloading:Boolean = false;
      
      protected var _reloadFinishTime:Number;
      
      protected var weaponIcon:Bitmap;
      
      private var _weaponData:Class;
      
      public function Weapon(param1:Class, param2:Number, param3:PlayerInputs, param4:Boolean)
      {
         super();
         this._shooterID = param2;
         this._inputs = param3;
         this.weaponHolder = new Sprite();
         var _loc5_:Shape = new Shape();
         _loc5_.graphics.beginFill(0);
         _loc5_.graphics.drawRect(0,-2,15,4);
         _loc5_.graphics.endFill();
         addChild(this.weaponHolder);
         var _loc6_:Array = [param1];
         this.weaponIcon = new Bitmap(new _loc6_[0].$icon());
         this.weaponIcon.smoothing = true;
         this.weaponIcon.scaleX = this.weaponIcon.scaleY = WEAPON_ICON_SCALE;
         if(param4 && GunGameMain.showWeaponIconOnChampion)
         {
            this.weaponHolder.addChild(this.weaponIcon);
            this.weaponIcon.x = -this.weaponIcon.width / 4;
            this.weaponIcon.y = -this.weaponIcon.height / 2;
         }
         this.triggerIdle = true;
         this.firePressedLastStep = false;
         this._weaponData = param1;
         this._ammoRemainingInMag.real = this._weaponData.$shotsPerMag;
      }
      
      public function get bulletSpawnPosition() : Point
      {
         return this._weaponData.$bulletSpawnPosition;
      }
      
      public function destroy() : *
      {
         this._inputs = null;
      }
      
      public function canReload() : Boolean
      {
         if(this._ammoRemainingInMag.real < this._weaponData.$shotsPerMag && this._currentlyReloading == false)
         {
            return true;
         }
         return false;
      }
      
      public function stepFrame(param1:Boolean) : Object
      {
         var _loc3_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc2_:Boolean = false;
         var _loc4_:Object = new Object();
         if(param1)
         {
            _loc4_.firedInCurrentStep = false;
            return _loc4_;
         }
         this.weaponAngle = Math.atan2(this._inputs.mousePosition.y - (parent.y + this.y),this._inputs.mousePosition.x - (parent.x + this.x));
         var _loc6_:Number = this.weaponAngle * (180 / Math.PI);
         if(_loc6_ > 90)
         {
            _loc7_ = _loc6_ - 90;
            _loc5_ = -(90 - _loc7_);
         }
         else if(_loc6_ < -90)
         {
            _loc7_ = _loc6_ + 90;
            _loc5_ = -(-90 - _loc7_);
         }
         else
         {
            _loc5_ = _loc6_;
         }
         this.weaponHolder.rotation = _loc5_;
         _loc8_ = Math.abs(this._weaponData.$fullAimDisplaceAmount * Math.cos(Math.PI / 2 - this.weaponAngle));
         if(this.weaponAngle > -(Math.PI / 2) && this.weaponAngle < Math.PI / 2)
         {
            this.weaponHolder.x = _loc8_;
            this.weaponIcon.scaleX = WEAPON_ICON_SCALE;
            this.weaponIcon.x = -this.weaponIcon.width / 4;
         }
         else
         {
            this.weaponHolder.x = -_loc8_;
            this.weaponIcon.scaleX = -WEAPON_ICON_SCALE;
            this.weaponIcon.x = this.weaponIcon.width / 4;
         }
         if(GameSession.localPlayerIndex == this._shooterID || Boolean(this._weaponData.$continuous))
         {
            if(this._inputs.reloadPressed && this.canReload())
            {
               this.startReload();
            }
            if(this._currentlyReloading)
            {
               if(this._reloadFinishTime < getTimer())
               {
                  this._currentlyReloading = false;
                  this._ammoRemainingInMag.real = this._weaponData.$shotsPerMag;
               }
            }
            if(this._inputs.firePressed && !this._currentlyReloading)
            {
               if(getTimer() > this.lastFireTime + this._weaponData.$fireRateDelay)
               {
                  if(Boolean(this._weaponData.$automatic) || this.firePressedLastStep == false)
                  {
                     this.lastFireTime = getTimer();
                     this.triggerIdle = false;
                     if(this._ammoRemainingInMag.real > 0)
                     {
                        _loc3_ = Number(GameSession.world.championArray[this._shooterID].projectileCounterWithoutIncreasing);
                        this.fireShot();
                        _loc2_ = true;
                     }
                     else if(this._weaponData != WD_NoWeapon)
                     {
                        dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,SoundDryFire,new Point(parent.x,parent.y),null,false));
                     }
                  }
                  if(this.firePressedLastStep == false && this._ammoRemainingInMag.real > 0)
                  {
                     if(this._weaponData.$startFireSound)
                     {
                        dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,this._weaponData.$startFireSound,new Point(parent.x,parent.y),"champion" + String(this._shooterID) + "startfiresound"));
                     }
                  }
               }
            }
            else
            {
               this.triggerIdle = true;
            }
         }
         if(this._inputs.firePressed)
         {
            this.firePressedLastStep = true;
         }
         else
         {
            this.firePressedLastStep = false;
         }
         _loc4_.firedInCurrentStep = _loc2_;
         _loc4_.fireIDOfShot = _loc3_;
         return _loc4_;
      }
      
      public function fireShot() : *
      {
         dispatchEvent(new WeaponFiredEvent(WeaponFiredEvent.WEAPON_FIRED,this.weaponAngle,this._shooterID,true));
         --this._ammoRemainingInMag.real;
      }
      
      public function startReload() : *
      {
         this._currentlyReloading = true;
         this._reloadFinishTime = getTimer() + this._weaponData.$reloadTime;
         dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,this._weaponData.$reloadSound,new Point(parent.x,parent.y),"champion" + String(this._shooterID) + "reloadsound",false));
      }
      
      public function get shotsPerMag() : Number
      {
         return this._weaponData.$shotsPerMag;
      }
      
      public function get ammoRemainingInMag() : Number
      {
         return this._ammoRemainingInMag.real;
      }
      
      public function get continuous() : Boolean
      {
         return this._weaponData.$continuous;
      }
      
      public function get weaponData() : Class
      {
         return this._weaponData;
      }
      
      public function get currentlyReloading() : Boolean
      {
         return this._currentlyReloading;
      }
      
      public function get reloadFinishTime() : Number
      {
         return this._reloadFinishTime;
      }
   }
}

