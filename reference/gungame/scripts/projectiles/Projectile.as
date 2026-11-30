// Readable reference copy - original obfuscated name: projectiles.§_-4O§
package projectiles
{
   import levels.*;
   import events.*;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.utils.getTimer;
   import particles.*;
   
   public class Projectile extends Sprite
   {
      
      public static var lagCompensationDivisor:Number = 1;
      
      public static var BOUNCE_DAMPING:Number = 0.8;
      
      public static var bounceSoundMinSpeed:Number = 2;
      
      public static var bounceSoundFullVolumeSpeed:Number = 5;
      
      public static var windInfluence:Number = 0;
      
      public static var waterDragX:Number = 0.95;
      
      public static var waterDragY:Number = 0.95;
      
      protected var launchSpeed:Number;
      
      protected var gravityMultiplier:Number;
      
      protected var _drag:Number;
      
      protected var _colBoxSize:Number;
      
      protected var trailParticles:Class;
      
      protected var projectileBitmapData:BitmapData;
      
      protected var lifetimeMs:Number;
      
      protected var loopSound:Class;
      
      protected var accelerationSpeedCap:Number = Infinity;
      
      protected var useDarkLightingGraphic:Boolean;
      
      protected var _id:Number;
      
      protected var startPosition:Point;
      
      protected var launchAngle:Number;
      
      protected var _shooterID:Number;
      
      protected var _shooterTeam:Number;
      
      protected var _shooterWeaponType:Class;
      
      protected var bounces:Boolean;
      
      protected var bounceFriction:Number;
      
      protected var explodesOnExpiry:Boolean = false;
      
      protected var _xVelocity:Number;
      
      protected var _yVelocity:Number;
      
      protected var iconBitmap:Bitmap;
      
      protected var bitmapRotator:Sprite;
      
      protected var _wallHitSound:Class = rico4;
      
      protected var _championHitSound:Class = kevlar4;
      
      protected var _hitParticles:Class;
      
      protected var levelModel:LevelData;
      
      protected var _championArray:Array;
      
      protected var _maxSearchDistance:Number = 20;
      
      protected var spawnTime:Number;
      
      protected var unusedProjectileFlagA:Boolean = false;
      
      protected var unusedProjectileNumber:Number;
      
      protected var unusedProjectileFlagB:Boolean = false;
      
      protected var unusedProjectilePoint:Point;
      
      public function Projectile()
      {
         super();
      }
      
      protected function initProjectile() : *
      {
         this.spawnTime = getTimer();
         this.x = this.startPosition.x;
         this.y = this.startPosition.y;
         this._xVelocity = Math.cos(this.launchAngle) * this.launchSpeed;
         this._yVelocity = Math.sin(this.launchAngle) * this.launchSpeed;
         var _loc1_:Shape = new Shape();
         _loc1_.graphics.beginFill(0);
         _loc1_.graphics.drawRect(0,0,this._colBoxSize,this._colBoxSize);
         _loc1_.graphics.endFill();
         if(!this.projectileBitmapData)
         {
            this.addChild(_loc1_);
         }
         else
         {
            if(this.levelModel.lightingID == 2 && this.useDarkLightingGraphic)
            {
               this.iconBitmap = new Bitmap(new BitmapFlakProjectile());
            }
            else
            {
               this.iconBitmap = new Bitmap(this.projectileBitmapData);
            }
            this.bitmapRotator = new Sprite();
            this.bitmapRotator.addChild(this.iconBitmap);
            this.addChild(this.bitmapRotator);
            this.iconBitmap.x = -this.iconBitmap.width;
            this.iconBitmap.y = -this.iconBitmap.height / 2;
            this.bitmapRotator.x = this._colBoxSize / 2;
            this.bitmapRotator.y = this._colBoxSize / 2;
            this.bitmapRotator.rotation = Math.atan2(this._yVelocity,this._xVelocity) * (180 / Math.PI);
         }
         PhysicsTicker.addEventListener("timerFramePhysics",this.stepFrame);
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage,false,0,true);
      }
      
      private function onAddedToStage(param1:Event) : *
      {
         if(this.trailParticles)
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,2,this.trailParticles,new Point(this.x + this._colBoxSize / 2,this.y + this._colBoxSize / 2),"projectile" + String(this._id)));
         }
         if(this.loopSound)
         {
            dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,this.loopSound,new Point(this.x,this.y),"projectileSound" + String(this._id)));
         }
      }
      
      private function wallHit(param1:Point) : *
      {
         dispatchEvent(new ProjectileEvent(ProjectileEvent.WALL_HIT,this._id,ChazTools.getClass(this),this._shooterID,this._shooterWeaponType,this.shooterTeam,NaN,null,param1));
      }
      
      private function championHit(param1:Number) : *
      {
         dispatchEvent(new ProjectileEvent(ProjectileEvent.CHAMPION_HIT,this._id,ChazTools.getClass(this),this._shooterID,this._shooterWeaponType,this._shooterTeam,param1,new Point(this._xVelocity / 4,this._yVelocity / 4)));
      }
      
      private function expired() : *
      {
         dispatchEvent(new ProjectileExpiredEvent(ProjectileExpiredEvent.EXPIRED,this._id,ChazTools.getClass(this),this._shooterID,this._shooterWeaponType,this._shooterTeam,this.explodesOnExpiry));
      }
      
      public function destroy() : *
      {
         this.deactivate();
         this.levelModel = null;
         this._championArray = null;
      }
      
      public function deactivate() : *
      {
         PhysicsTicker.removeEventListener("timerFramePhysics",this.stepFrame);
         removeEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         if(this.trailParticles)
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.STOP_PARTICLE,2,null,null,"projectile" + String(this._id)));
         }
         if(this.loopSound)
         {
            dispatchEvent(new SoundEvent(SoundEvent.STOP_SOUND,null,null,"projectileSound" + String(this._id)));
         }
      }
      
      private function stepFrame(param1:Event) : *
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc14_:* = undefined;
         var _loc20_:Number = NaN;
         var _loc21_:Number = NaN;
         var _loc22_:Number = NaN;
         var _loc23_:Number = NaN;
         var _loc24_:* = undefined;
         var _loc25_:* = undefined;
         var _loc26_:Number = NaN;
         var _loc6_:Number = getTimer();
         if(_loc6_ - this.spawnTime > this.lifetimeMs)
         {
            this.expired();
            return;
         }
         if(Math.sqrt(this._xVelocity * this._xVelocity + this._yVelocity * this._yVelocity) < this.accelerationSpeedCap || this._drag > 0)
         {
            this._xVelocity *= 1 - this._drag;
            this._yVelocity *= 1 - this._drag;
         }
         this._yVelocity += this.gravityMultiplier * this.levelModel.gravity;
         this._xVelocity += WindParticleLayer.windSpeedX * windInfluence;
         var _loc7_:Number = Infinity;
         var _loc8_:Number = Infinity;
         var _loc9_:Number = Infinity;
         var _loc10_:Number = Infinity;
         _loc2_ = Math.floor(this.x / this.levelModel.brickSize);
         _loc3_ = Math.floor((this.x + this._colBoxSize) / this.levelModel.brickSize);
         _loc4_ = Math.floor(this.y / this.levelModel.brickSize);
         _loc5_ = Math.floor((this.y + this._colBoxSize) / this.levelModel.brickSize);
         if(this._xVelocity < 0)
         {
            _loc11_ = this.x;
         }
         else
         {
            _loc11_ = this.x + this._colBoxSize;
         }
         if(this._yVelocity < 0)
         {
            _loc12_ = this.y;
         }
         else
         {
            _loc12_ = this.y + this._colBoxSize;
         }
         var _loc13_:Boolean = false;
         _loc14_ = _loc2_;
         while(_loc14_ <= _loc3_)
         {
            _loc24_ = _loc4_;
            while(_loc24_ <= _loc5_)
            {
               if(_loc14_ >= 0 && _loc24_ >= 0 && _loc14_ < this.levelModel.levelWidth && _loc24_ < this.levelModel.levelHeight)
               {
                  if(Boolean(this.levelModel.brickArray[_loc14_][_loc24_].medium) && Boolean(this.levelModel.brickArray[_loc14_][_loc24_].medium.water) && !_loc13_)
                  {
                     _loc13_ = true;
                     this._yVelocity -= this.gravityMultiplier * this.levelModel.gravity * 0.9;
                     this._xVelocity *= waterDragX;
                     this._yVelocity *= waterDragY;
                     break;
                  }
               }
               _loc24_++;
            }
            _loc14_++;
         }
         var _loc15_:Boolean = false;
         _loc14_ = _loc2_;
         while(_loc14_ <= _loc3_)
         {
            _loc24_ = _loc4_;
            while(_loc24_ <= _loc5_)
            {
               if(_loc14_ >= 0 && _loc24_ >= 0 && _loc14_ < this.levelModel.levelWidth && _loc24_ < this.levelModel.levelHeight)
               {
                  if(Boolean(this.levelModel.brickArray[_loc14_][_loc24_].block) && Boolean(this.levelModel.brickArray[_loc14_][_loc24_].block.boostVector) && !_loc15_)
                  {
                     this._yVelocity += this.levelModel.brickArray[_loc14_][_loc24_].block.boostVector.y;
                     if(this._yVelocity < 8 * this.levelModel.brickArray[_loc14_][_loc24_].block.boostVector.y)
                     {
                        this._yVelocity = 8 * this.levelModel.brickArray[_loc14_][_loc24_].block.boostVector.y;
                     }
                     if(Math.abs(this._xVelocity) < 16)
                     {
                        this._xVelocity += this.levelModel.brickArray[_loc14_][_loc24_].block.boostVector.x;
                     }
                     _loc15_ = true;
                  }
               }
               _loc24_++;
            }
            _loc14_++;
         }
         var _loc16_:Number = -1;
         var _loc17_:Boolean = false;
         var _loc18_:Boolean = false;
         var _loc19_:Point = null;
         if(GameSession.localPlayerIndex == 0)
         {
            _loc25_ = 0;
            while(_loc25_ < this._championArray.length)
            {
               if(this._championArray[_loc25_])
               {
                  this._championArray[_loc25_].rewindPosition(GameSession.players[this._shooterID].ping / lagCompensationDivisor);
               }
               _loc25_++;
            }
         }
         _loc14_ = 0;
         while(_loc14_ < this._championArray.length)
         {
            if(Boolean(this._championArray[_loc14_]) && Boolean(_loc14_ != this._shooterID) && (this._championArray[_loc14_].team != this._shooterTeam || this._championArray[_loc14_].team == 0))
            {
               _loc20_ = Number(this._championArray[_loc14_].x);
               _loc21_ = this._championArray[_loc14_].x + this._championArray[_loc14_].championWidth;
               _loc22_ = Number(this._championArray[_loc14_].y);
               _loc23_ = this._championArray[_loc14_].y + this._championArray[_loc14_].championHeight;
               if(Boolean(ChazTools.doesLineIntersectRectangle(_loc20_,_loc22_,_loc21_,_loc23_,this.x,this.y,this.x + this._xVelocity,this.y + this._yVelocity)) || Boolean(ChazTools.doesLineIntersectRectangle(_loc20_,_loc22_,_loc21_,_loc23_,this.x + this._colBoxSize,this.y,this.x + this._colBoxSize + this._xVelocity,this.y + this._yVelocity)) || Boolean(ChazTools.doesLineIntersectRectangle(_loc20_,_loc22_,_loc21_,_loc23_,this.x,this.y + this._colBoxSize,this.x + this._xVelocity,this.y + this._colBoxSize + this._yVelocity)) || Boolean(ChazTools.doesLineIntersectRectangle(_loc20_,_loc22_,_loc21_,_loc23_,this.x + this._colBoxSize,this.y + this._colBoxSize,this.x + this._colBoxSize + this._xVelocity,this.y + this._colBoxSize + this._yVelocity)))
               {
                  _loc18_ = true;
                  _loc16_ = _loc14_;
                  _loc9_ = this._championArray[_loc14_].x + this._championArray[_loc14_].championWidth / 2 - this.x;
                  _loc10_ = this._championArray[_loc14_].y + this._championArray[_loc14_].championHeight / 2 - this.y;
                  break;
               }
            }
            _loc14_++;
         }
         if(GameSession.localPlayerIndex == 0)
         {
            _loc25_ = 0;
            while(_loc25_ < this._championArray.length)
            {
               if(this._championArray[_loc25_])
               {
                  this._championArray[_loc25_].restorePosition();
               }
               _loc25_++;
            }
         }
         _loc14_ = _loc4_;
         while(_loc14_ <= _loc5_)
         {
            if(this._xVelocity > 0)
            {
               _loc24_ = _loc3_;
               while(_loc24_ < Math.min(_loc3_ + this._maxSearchDistance,this.levelModel.levelWidth))
               {
                  if(_loc14_ >= 0 && _loc24_ >= 0 && _loc14_ < this.levelModel.levelHeight && _loc24_ < this.levelModel.levelWidth)
                  {
                     if(Boolean(this.levelModel.brickArray[_loc24_][_loc14_].block) && Boolean(this.levelModel.brickArray[_loc24_][_loc14_].block.stopsWeapons) && this.levelModel.brickArray[_loc24_][_loc14_].block.health > 0)
                     {
                        if(Math.abs(_loc24_ * this.levelModel.brickSize - _loc11_) < Math.abs(_loc7_))
                        {
                           _loc7_ = _loc24_ * this.levelModel.brickSize - _loc11_;
                           _loc19_ = new Point(_loc24_,_loc14_);
                        }
                     }
                  }
                  _loc24_++;
               }
            }
            else if(this._xVelocity < 0)
            {
               _loc24_ = _loc2_;
               while(_loc24_ >= Math.max(_loc2_ - this._maxSearchDistance,0))
               {
                  if(_loc14_ >= 0 && _loc24_ >= 0 && _loc14_ < this.levelModel.levelHeight && _loc24_ < this.levelModel.levelWidth)
                  {
                     if(Boolean(this.levelModel.brickArray[_loc24_][_loc14_].block) && Boolean(this.levelModel.brickArray[_loc24_][_loc14_].block.stopsWeapons) && this.levelModel.brickArray[_loc24_][_loc14_].block.health > 0)
                     {
                        if(Math.abs(_loc24_ * this.levelModel.brickSize + this.levelModel.brickSize - _loc11_) < Math.abs(_loc7_))
                        {
                           _loc7_ = _loc24_ * this.levelModel.brickSize + this.levelModel.brickSize - _loc11_;
                           _loc19_ = new Point(_loc24_,_loc14_);
                        }
                     }
                  }
                  _loc24_--;
               }
            }
            _loc14_++;
         }
         if(Math.abs(_loc7_) < Math.abs(this._xVelocity))
         {
            _loc17_ = true;
         }
         if(!_loc17_ && !_loc18_)
         {
            this.x += this._xVelocity;
         }
         else if(!_loc18_ && _loc17_ || _loc17_ && _loc18_ && Math.abs(_loc7_) < Math.abs(_loc9_))
         {
            if(this._xVelocity > 0)
            {
               this.x += Math.min(this._xVelocity,_loc7_);
               this.x += -0.1;
            }
            else
            {
               this.x += Math.max(this._xVelocity,_loc7_);
               this.x += 0.1;
            }
            if(this.bounces)
            {
               this._xVelocity = -(this._xVelocity * BOUNCE_DAMPING);
               this._yVelocity *= BOUNCE_DAMPING;
               if(Math.abs(this._xVelocity) > bounceSoundMinSpeed)
               {
                  _loc26_ = ChazTools.logarithmicVolume(ChazTools.inBetween(0,1,Math.abs(this._xVelocity / bounceSoundFullVolumeSpeed)));
                  dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,this._wallHitSound,new Point(this.x,this.y),null,false,NaN,_loc26_));
               }
            }
            else
            {
               this.wallHit(_loc19_);
            }
            return;
         }
         _loc17_ = false;
         _loc19_ = null;
         _loc2_ = Math.floor(this.x / this.levelModel.brickSize);
         _loc3_ = Math.floor((this.x + this._colBoxSize) / this.levelModel.brickSize);
         _loc4_ = Math.floor(this.y / this.levelModel.brickSize);
         _loc5_ = Math.floor((this.y + this._colBoxSize) / this.levelModel.brickSize);
         if(this._xVelocity < 0)
         {
            _loc11_ = this.x;
         }
         else
         {
            _loc11_ = this.x + this._colBoxSize;
         }
         if(this._yVelocity < 0)
         {
            _loc12_ = this.y;
         }
         else
         {
            _loc12_ = this.y + this._colBoxSize;
         }
         _loc14_ = _loc2_;
         while(_loc14_ <= _loc3_)
         {
            if(this._yVelocity > 0)
            {
               _loc24_ = _loc5_;
               while(_loc24_ < Math.min(_loc5_ + this._maxSearchDistance,this.levelModel.levelHeight))
               {
                  if(_loc14_ >= 0 && _loc24_ >= 0 && _loc14_ < this.levelModel.levelWidth && _loc24_ < this.levelModel.levelHeight)
                  {
                     if(Boolean(this.levelModel.brickArray[_loc14_][_loc24_].block) && Boolean(this.levelModel.brickArray[_loc14_][_loc24_].block.stopsWeapons) && this.levelModel.brickArray[_loc14_][_loc24_].block.health > 0)
                     {
                        if(_loc24_ * this.levelModel.brickSize - _loc12_ < _loc8_)
                        {
                           _loc8_ = _loc24_ * this.levelModel.brickSize - _loc12_;
                           _loc19_ = new Point(_loc14_,_loc24_);
                        }
                     }
                  }
                  _loc24_++;
               }
            }
            else if(this._yVelocity < 0)
            {
               _loc24_ = _loc4_;
               while(_loc24_ >= Math.max(_loc4_ - this._maxSearchDistance,0))
               {
                  if(_loc14_ >= 0 && _loc24_ >= 0 && _loc14_ < this.levelModel.levelWidth && _loc24_ < this.levelModel.levelHeight)
                  {
                     if(Boolean(this.levelModel.brickArray[_loc14_][_loc24_].block) && Boolean(this.levelModel.brickArray[_loc14_][_loc24_].block.stopsWeapons) && this.levelModel.brickArray[_loc14_][_loc24_].block.health > 0)
                     {
                        if(Math.abs(_loc24_ * this.levelModel.brickSize + this.levelModel.brickSize - _loc12_) < Math.abs(_loc8_))
                        {
                           _loc8_ = _loc24_ * this.levelModel.brickSize + this.levelModel.brickSize - _loc12_;
                           _loc19_ = new Point(_loc14_,_loc24_);
                        }
                     }
                  }
                  _loc24_--;
               }
            }
            _loc14_++;
         }
         if(Math.abs(_loc8_) < Math.abs(this._yVelocity))
         {
            _loc17_ = true;
         }
         if(!_loc17_)
         {
            this.y += this._yVelocity;
         }
         else if(!_loc18_ && _loc17_ || _loc17_ && _loc18_ && Math.abs(_loc8_) < Math.abs(_loc10_))
         {
            if(this._yVelocity > 0)
            {
               this.y += Math.min(this._yVelocity,_loc8_);
               this.y += -0.1;
            }
            else
            {
               this.y += Math.max(this._yVelocity,_loc8_);
               this.y += 0.1;
            }
            if(this.bounces)
            {
               this._yVelocity = -(this._yVelocity * BOUNCE_DAMPING);
               this._xVelocity *= BOUNCE_DAMPING;
               if(Math.abs(this._yVelocity) > bounceSoundMinSpeed)
               {
                  _loc26_ = ChazTools.logarithmicVolume(ChazTools.inBetween(0,1,Math.abs(this._yVelocity / bounceSoundFullVolumeSpeed)));
                  dispatchEvent(new SoundEvent(SoundEvent.START_SOUND,this._wallHitSound,new Point(this.x,this.y),null,false,NaN,_loc26_));
               }
            }
            else
            {
               this.wallHit(_loc19_);
            }
            return;
         }
         if(_loc18_)
         {
            if(this._xVelocity > 0)
            {
               this.x += Math.min(this._xVelocity,_loc9_);
            }
            else
            {
               this.x += Math.max(this._xVelocity,_loc9_);
            }
            if(this._yVelocity > 0)
            {
               this.y += Math.min(this._yVelocity,_loc10_);
            }
            else
            {
               this.y += Math.max(this._yVelocity,_loc10_);
            }
            this.championHit(_loc16_);
            return;
         }
         if(this.trailParticles)
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.MOVE_PARTICLE,2,null,new Point(this.x + this._colBoxSize / 2,this.y + this._colBoxSize / 2),"projectile" + String(this._id),new Point(this._xVelocity,this._yVelocity)));
         }
         if(this.loopSound)
         {
            dispatchEvent(new SoundEvent(SoundEvent.MOVE_SOUND,null,new Point(this.x,this.y),"projectileSound" + String(this._id)));
         }
         if(this.iconBitmap)
         {
            this.bitmapRotator.rotation = Math.atan2(this._yVelocity,this._xVelocity) * (180 / Math.PI);
         }
         this.checkOutOfBounds();
      }
      
      private function checkOutOfBounds() : *
      {
         if(this.x < -1000 || this.y < -1000 || this.x > this.levelModel.levelWidth * this.levelModel.brickSize + 1000 || this.y > this.levelModel.levelHeight * this.levelModel.brickSize + 1000)
         {
            dispatchEvent(new Event("OUT_OF_BOUNDS"));
         }
      }
      
      public function get id() : Number
      {
         return this._id;
      }
      
      public function get shooterID() : Number
      {
         return this._shooterID;
      }
      
      public function get wallHitSound() : Class
      {
         return this._wallHitSound;
      }
      
      public function get hitParticles() : Class
      {
         return this._hitParticles;
      }
      
      public function get championHitSound() : Class
      {
         return this._championHitSound;
      }
      
      public function get colBoxSize() : Number
      {
         return this._colBoxSize;
      }
      
      public function get xVelocity() : Number
      {
         return this._xVelocity;
      }
      
      public function get yVelocity() : Number
      {
         return this._yVelocity;
      }
      
      public function get shooterTeam() : Number
      {
         return this._shooterTeam;
      }
   }
}

