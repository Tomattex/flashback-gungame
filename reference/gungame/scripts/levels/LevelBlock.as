// Readable reference copy - original obfuscated name: §_-Xl§.§_-9V§
package levels
{
   import flash.display.BitmapData;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class LevelBlock
   {
      
      private var _type:Number;
      
      private var _collide:Vector.<Boolean>;
      
      private var healthValue:int;
      
      public var fullHealth:int;
      
      public var bitmapData:BitmapData;
      
      public var crackBitmapDataOriginal:BitmapData;
      
      public var crackBitmapDataLayered:BitmapData;
      
      public var drawInFront:Boolean;
      
      public var boostVector:Point;
      
      public var affectsLight:Boolean;
      
      public var denyFiring:Boolean;
      
      public var stopsWeapons:Boolean;
      
      public var denyFlagCarrier:Boolean;
      
      public var water:Boolean;
      
      public function LevelBlock(param1:Number, param2:Number = 12345)
      {
         super();
         if(this.isValidType(param1))
         {
            this._type = param1;
            switch(param1)
            {
               case 1:
                  if(param2 == 12345)
                  {
                     param2 = 100;
                  }
                  this.drawInFront = false;
                  this.affectsLight = true;
                  this.denyFiring = false;
                  this.stopsWeapons = true;
                  this.denyFlagCarrier = false;
                  this.water = false;
                  break;
               case 2:
                  param2 = 99999;
                  this.affectsLight = true;
                  this.denyFiring = true;
                  this.stopsWeapons = true;
                  this.denyFlagCarrier = true;
                  this.water = false;
                  break;
               case 3:
                  param2 = 99999;
                  this.affectsLight = true;
                  this.denyFiring = true;
                  this.stopsWeapons = true;
                  this.denyFlagCarrier = true;
                  this.water = false;
                  break;
               case 4:
                  param2 = 99999;
                  this.drawInFront = true;
                  this.affectsLight = true;
                  this.denyFiring = true;
                  this.stopsWeapons = true;
                  this.denyFlagCarrier = true;
                  this.water = false;
                  break;
               case 5:
                  if(param2 == 12345)
                  {
                     param2 = 100;
                  }
                  this.drawInFront = false;
                  this.boostVector = new Point(0,-2);
                  this.affectsLight = false;
                  this.denyFiring = false;
                  this.stopsWeapons = false;
                  this.denyFlagCarrier = false;
                  this.water = false;
                  break;
               case 6:
                  if(param2 == 12345)
                  {
                     param2 = 100;
                  }
                  this.drawInFront = false;
                  this.boostVector = new Point(-4.1,-0.8);
                  this.affectsLight = false;
                  this.denyFiring = false;
                  this.stopsWeapons = false;
                  this.denyFlagCarrier = false;
                  this.water = false;
                  break;
               case 7:
                  if(param2 == 12345)
                  {
                     param2 = 100;
                  }
                  this.drawInFront = false;
                  this.boostVector = new Point(4.1,-0.8);
                  this.affectsLight = false;
                  this.denyFiring = false;
                  this.stopsWeapons = false;
                  this.denyFlagCarrier = false;
                  this.water = false;
                  break;
               case 8:
                  param2 = 99999;
                  this.affectsLight = true;
                  this.denyFiring = false;
                  this.stopsWeapons = true;
                  this.denyFlagCarrier = false;
                  this.water = false;
                  break;
               case 9:
                  param2 = 99999;
                  this.drawInFront = true;
                  this.affectsLight = true;
                  this.denyFiring = true;
                  this.stopsWeapons = false;
                  this.denyFlagCarrier = false;
                  this.water = true;
            }
            this.healthValue = param2;
            this.fullHealth = param2;
            if(param1 == 1)
            {
               this._collide = new <Boolean>[true,true,true];
            }
            else if(param1 == 2)
            {
               this._collide = new <Boolean>[true,false,true];
            }
            else if(param1 == 3)
            {
               this._collide = new <Boolean>[true,true,false];
            }
            else if(param1 == 4)
            {
               this._collide = new <Boolean>[true,true,true];
            }
            else if(param1 == 5)
            {
               this._collide = new <Boolean>[false,false,false];
            }
            else if(param1 == 6)
            {
               this._collide = new <Boolean>[false,false,false];
            }
            else if(param1 == 7)
            {
               this._collide = new <Boolean>[false,false,false];
            }
            else if(param1 == 8)
            {
               this._collide = new <Boolean>[true,true,true];
            }
            else if(param1 == 9)
            {
               this._collide = new <Boolean>[false,false,false];
            }
            return;
         }
         throw new Error("Brick failed to set to invalid type: " + param1);
      }
      
      private function isValidType(param1:Number) : Boolean
      {
         if(param1 <= 9)
         {
            return true;
         }
         return false;
      }
      
      public function set health(param1:Number) : *
      {
         this.healthValue = param1;
         this.crackBitmapDataLayered.fillRect(new Rectangle(0,0,this.crackBitmapDataLayered.width,this.crackBitmapDataLayered.height),0);
         var _loc2_:Number = (1 - this.healthValue / this.fullHealth) * 9;
         if(_loc2_ == Infinity)
         {
            _loc2_ = 9;
         }
         var _loc3_:* = 0;
         while(_loc3_ <= _loc2_)
         {
            this.crackBitmapDataLayered.copyPixels(this.crackBitmapDataOriginal,new Rectangle(0,0,this.crackBitmapDataOriginal.width,this.crackBitmapDataOriginal.height),new Point(0,0),null,null,true);
            _loc3_++;
         }
      }
      
      public function get health() : Number
      {
         return this.healthValue;
      }
      
      public function get collide() : Vector.<Boolean>
      {
         return this._collide;
      }
      
      public function get type() : Number
      {
         return this._type;
      }
   }
}

