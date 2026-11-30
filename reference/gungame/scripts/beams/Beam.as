// Readable reference copy - original obfuscated name: beams.Beam
package beams
{
   import caurina_transitions.Tweener;
   import levels.*;
   import events.*;
   import flash.display.BitmapData;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.geom.Point;
   import flash.utils.*;
   import projectiles.*;
   
   public class Beam extends Sprite
   {
      
      public static var lagCompensationDivisor:Number = 1;
      
      protected var launchSpeed:Number;
      
      protected var _id:Number;
      
      protected var beamTypeClass:Class;
      
      protected var startPosition:Point;
      
      protected var directionAngle:Number;
      
      protected var _shooterID:Number;
      
      protected var _shooterTeam:Number;
      
      protected var _shooterWeaponType:Class;
      
      protected var _xVelocity:Number;
      
      protected var _yVelocity:Number;
      
      protected var tracePoint:Point;
      
      protected var traceCell:Point;
      
      protected var levelModel:LevelData;
      
      protected var _championArray:Array;
      
      protected var _maxSearchDistance:Number = 60;
      
      protected var expireTimeout:*;
      
      public function Beam(param1:Class, param2:LevelData, param3:Array, param4:Number, param5:Point, param6:Number, param7:Number, param8:Number, param9:Class)
      {
         super();
         this.levelModel = param2;
         this._championArray = param3;
         this._id = param4;
         this.beamTypeClass = param1;
         this.directionAngle = param6;
         this.startPosition = param5;
         this._shooterID = param7;
         this._shooterTeam = param8;
         this._shooterWeaponType = param9;
         this._maxSearchDistance = this.beamTypeClass.$range;
      }
      
      public function fireBeam() : *
      {
         var _loc2_:BeamEvent = null;
         var _loc1_:Object = this.traceBeam();
         if(!GunGameMain.isHeadlessMode)
         {
            this.drawBeamGraphic(this.startPosition,_loc1_.position);
         }
         this.expireTimeout = setTimeout(this.triggerExpire,this.beamTypeClass.$stayTime);
         if(_loc1_.hit >= 0)
         {
            _loc2_ = new BeamEvent(BeamEvent.CHAMPION_HIT,this._id,this.beamTypeClass,this._shooterID,this._shooterWeaponType,this._shooterTeam,_loc1_.hit,new Point(Math.cos(this.directionAngle) * this.beamTypeClass.$gibPower,Math.sin(this.directionAngle) * this.beamTypeClass.$gibPower),null,_loc1_.position);
            this.dispatchEvent(_loc2_);
         }
         else if(_loc1_.hit == "wall")
         {
            _loc2_ = new BeamEvent(BeamEvent.WALL_HIT,this._id,this.beamTypeClass,this._shooterID,this._shooterWeaponType,this._shooterTeam,NaN,new Point(Math.cos(this.directionAngle) * this.beamTypeClass.$gibPower,Math.sin(this.directionAngle) * this.beamTypeClass.$gibPower),_loc1_.blockPosition);
            this.dispatchEvent(_loc2_);
         }
      }
      
      private function triggerExpire() : *
      {
         var _loc1_:BeamEvent = new BeamEvent(BeamEvent.EXPIRED,this._id);
         this.dispatchEvent(_loc1_);
      }
      
      private function traceBeam() : Object
      {
         var divisor:Number = NaN;
         var ci:* = undefined;
         var i:* = undefined;
         var k:* = undefined;
         var championHitResult:Number = NaN;
         var checkStillInRange:Function = function():Boolean
         {
            if(Math.sqrt((tracePoint.x - startPosition.x) * (tracePoint.x - startPosition.x) + (tracePoint.y - startPosition.y) * (tracePoint.y - startPosition.y)) < _maxSearchDistance * levelModel.brickSize * 0.5)
            {
               return true;
            }
            return false;
         };
         var returnObject:Object = new Object();
         this._xVelocity = Math.cos(this.directionAngle) * this.levelModel.brickSize;
         this._yVelocity = Math.sin(this.directionAngle) * this.levelModel.brickSize;
         if(Math.abs(this._xVelocity) > Math.abs(this._yVelocity))
         {
            divisor = Math.abs(this._xVelocity);
            this._xVelocity /= divisor;
            this._yVelocity /= divisor;
         }
         else
         {
            divisor = Math.abs(this._yVelocity);
            this._xVelocity /= divisor;
            this._yVelocity /= divisor;
         }
         this._xVelocity *= this.levelModel.brickSize / 2;
         this._yVelocity *= this.levelModel.brickSize / 2;
         this.tracePoint = new Point();
         this.tracePoint.x = this.startPosition.x;
         this.tracePoint.y = this.startPosition.y;
         this.traceCell = new Point();
         this.traceCell.x = Math.floor(this.tracePoint.x / this.levelModel.brickSize);
         this.traceCell.y = Math.floor(this.tracePoint.y / this.levelModel.brickSize);
         if(GameSession.localPlayerIndex == 0)
         {
            ci = 0;
            while(ci < this._championArray.length)
            {
               if(this._championArray[ci])
               {
                  this._championArray[ci].rewindPosition(GameSession.players[this._shooterID].ping / lagCompensationDivisor);
               }
               ci++;
            }
         }
         i = 0;
         loop1:
         while(i < this._maxSearchDistance)
         {
            this.tracePoint.x += this._xVelocity;
            this.tracePoint.y += this._yVelocity;
            this.traceCell.x = Math.floor(this.tracePoint.x / this.levelModel.brickSize);
            this.traceCell.y = Math.floor(this.tracePoint.y / this.levelModel.brickSize);
            if(this.isNearChampionCell())
            {
               this.tracePoint.x -= this._xVelocity;
               this.tracePoint.y -= this._yVelocity;
               k = 0;
               while(k < this.levelModel.brickSize)
               {
                  this.tracePoint.x += this._xVelocity / (this.levelModel.brickSize / 2);
                  this.tracePoint.y += this._yVelocity / (this.levelModel.brickSize / 2);
                  this.traceCell.x = Math.floor(this.tracePoint.x / this.levelModel.brickSize);
                  this.traceCell.y = Math.floor(this.tracePoint.y / this.levelModel.brickSize);
                  if(checkStillInRange() == false)
                  {
                     this.tracePoint.x = this.startPosition.x + this._maxSearchDistance * this.levelModel.brickSize * 0.5 * Math.cos(this.directionAngle);
                     this.tracePoint.y = this.startPosition.y + this._maxSearchDistance * this.levelModel.brickSize * 0.5 * Math.sin(this.directionAngle);
                     break loop1;
                  }
                  championHitResult = this.findChampionAtTracePoint();
                  if(championHitResult >= 0)
                  {
                     this.restoreRewoundChampions();
                     returnObject.hit = championHitResult;
                     returnObject.position = new Point(this.tracePoint.x,this.tracePoint.y);
                     return returnObject;
                  }
                  k++;
               }
            }
            if(this.isTraceCellSolid())
            {
               this.tracePoint.x -= this._xVelocity;
               this.tracePoint.y -= this._yVelocity;
               this._xVelocity /= this.levelModel.brickSize / 2;
               this._yVelocity /= this.levelModel.brickSize / 2;
               k = 0;
               while(k < this.levelModel.brickSize)
               {
                  this.tracePoint.x += this._xVelocity;
                  this.tracePoint.y += this._yVelocity;
                  this.traceCell.x = Math.floor(this.tracePoint.x / this.levelModel.brickSize);
                  this.traceCell.y = Math.floor(this.tracePoint.y / this.levelModel.brickSize);
                  if(checkStillInRange() == false)
                  {
                     this.tracePoint.x = this.startPosition.x + this._maxSearchDistance * this.levelModel.brickSize * 0.5 * Math.cos(this.directionAngle);
                     this.tracePoint.y = this.startPosition.y + this._maxSearchDistance * this.levelModel.brickSize * 0.5 * Math.sin(this.directionAngle);
                     break;
                  }
                  if(this.isTraceCellSolid())
                  {
                     this.restoreRewoundChampions();
                     returnObject.hit = "wall";
                     returnObject.position = new Point(this.tracePoint.x,this.tracePoint.y);
                     returnObject.blockPosition = new Point(this.traceCell.x,this.traceCell.y);
                     return returnObject;
                  }
                  k++;
               }
            }
            i++;
         }
         if(checkStillInRange() == false)
         {
            this.tracePoint.x = this.startPosition.x + this._maxSearchDistance * this.levelModel.brickSize * 0.5 * Math.cos(this.directionAngle);
            this.tracePoint.y = this.startPosition.y + this._maxSearchDistance * this.levelModel.brickSize * 0.5 * Math.sin(this.directionAngle);
         }
         this.restoreRewoundChampions();
         returnObject.hit = "none";
         returnObject.position = new Point(this.tracePoint.x,this.tracePoint.y);
         return returnObject;
      }
      
      private function restoreRewoundChampions() : *
      {
         var _loc1_:* = undefined;
         if(GameSession.localPlayerIndex == 0)
         {
            _loc1_ = 0;
            while(_loc1_ < this._championArray.length)
            {
               if(this._championArray[_loc1_])
               {
                  this._championArray[_loc1_].restorePosition();
               }
               _loc1_++;
            }
         }
      }
      
      private function isTraceCellSolid() : Boolean
      {
         if(Boolean(this.traceCell.x >= 0 && this.traceCell.y >= 0 && this.traceCell.x < this.levelModel.levelWidth && this.traceCell.y < this.levelModel.levelHeight && this.levelModel.brickArray[this.traceCell.x][this.traceCell.y].block) && Boolean(this.levelModel.brickArray[this.traceCell.x][this.traceCell.y].block.health > 0) && Boolean(this.levelModel.brickArray[this.traceCell.x][this.traceCell.y].block.stopsWeapons))
         {
            return true;
         }
         return false;
      }
      
      private function isNearChampionCell() : Boolean
      {
         var _loc2_:Array = null;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         var _loc1_:* = 0;
         while(_loc1_ < this._championArray.length)
         {
            if(Boolean(this._championArray[_loc1_]) && (Boolean(this._championArray[_loc1_].team != this._shooterTeam || this._shooterTeam == 0)) && _loc1_ != this._shooterID)
            {
               _loc2_ = this._championArray[_loc1_].getXLoXHiYLoYHi();
               _loc3_ = Number(_loc2_[0]);
               _loc4_ = Number(_loc2_[1]);
               _loc5_ = Number(_loc2_[2]);
               _loc6_ = Number(_loc2_[3]);
               if(this.traceCell.x >= _loc3_ && this.traceCell.x <= _loc4_ && this.traceCell.y >= _loc5_ && this.traceCell.y <= _loc6_)
               {
                  return true;
               }
            }
            _loc1_++;
         }
         return false;
      }
      
      private function findChampionAtTracePoint() : Number
      {
         var _loc1_:* = 0;
         while(_loc1_ < this._championArray.length)
         {
            if(Boolean(this._championArray[_loc1_]) && (Boolean(this._championArray[_loc1_].team != this._shooterTeam || this._shooterTeam == 0)) && _loc1_ != this._shooterID)
            {
               if(this.tracePoint.x >= this._championArray[_loc1_].x && this.tracePoint.x <= this._championArray[_loc1_].x + this._championArray[_loc1_].championWidth && this.tracePoint.y >= this._championArray[_loc1_].y && this.tracePoint.y <= this._championArray[_loc1_].y + this._championArray[_loc1_].championHeight)
               {
                  return _loc1_;
               }
            }
            _loc1_++;
         }
         return -1;
      }
      
      private function drawBeamGraphic(param1:Point, param2:Point) : *
      {
         var _loc3_:Shape = new Shape();
         _loc3_.graphics.lineStyle(1,16711680,1);
         _loc3_.graphics.moveTo(param1.x,param1.y);
         _loc3_.graphics.lineTo(param2.x,param2.y);
         var _loc4_:Point = new Point();
         _loc4_.x = param1.x - param2.x;
         _loc4_.y = param1.y - param2.y;
         var _loc5_:Number = _loc4_.length;
         var _loc6_:Sprite = new Sprite();
         var _loc7_:Shape = new Shape();
         if(++this.beamTypeClass.$graphicCounter >= this.beamTypeClass.$graphicArray.length)
         {
            this.beamTypeClass.$graphicCounter = 0;
         }
         var _loc8_:BitmapData = new this.beamTypeClass.$graphicArray[this.beamTypeClass.$graphicCounter]();
         _loc7_.graphics.beginBitmapFill(_loc8_,null,true,true);
         _loc7_.graphics.drawRect(0,0,_loc5_,_loc8_.height);
         _loc7_.graphics.endFill();
         _loc7_.x = 0;
         _loc7_.y = -(_loc8_.height / 2);
         _loc6_.addChild(_loc7_);
         _loc6_.rotation = Math.atan2(_loc4_.y,_loc4_.x) * (180 / Math.PI) + 180;
         addChild(_loc6_);
         _loc6_.x = param1.x;
         _loc6_.y = param1.y;
         if(this.beamTypeClass.$fade)
         {
            Tweener.addTween(_loc6_,{
               "alpha":0,
               "time":this.beamTypeClass.$stayTime / 1000,
               "transition":"linear"
            });
         }
      }
      
      public function destroy() : *
      {
         this.levelModel = null;
         this._championArray = null;
         clearTimeout(this.expireTimeout);
      }
   }
}

