// Readable reference copy - original obfuscated name: ChazTools
package
{
   import emblems.EmblemData;
   import levels.LevelDataRaw;
   import flash.display.BitmapData;
   import flash.display.Graphics;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.utils.*;
   
   public class ChazTools
   {
      
      public static var $volumeexp:Number = 6;
      
      public static var SK:String = "2s5v8igq";
      
      public function ChazTools()
      {
         super();
      }
      
      public static function getClass(param1:Object) : Class
      {
         return Class(getDefinitionByName(getQualifiedClassName(param1)));
      }
      
      public static function doBoxesIntersect(param1:Number, param2:Number, param3:Number, param4:Number, param5:Number, param6:Number, param7:Number, param8:Number) : *
      {
         var _loc9_:Number = Math.abs(param2 - param1);
         var _loc10_:Number = Math.abs(param4 - param3);
         var _loc11_:Number = Math.abs(param6 - param5);
         var _loc12_:Number = Math.abs(param8 - param7);
         return Math.abs(param1 - param5) * 2 < _loc9_ + _loc11_ && Math.abs(param3 - param7) * 2 < _loc10_ + _loc12_;
      }
      
      public static function keyStringFromKeyCode(param1:Number) : String
      {
         if(param1 >= 65 && param1 <= 90 || param1 >= 48 && param1 <= 57)
         {
            return String.fromCharCode(param1);
         }
         if(param1 == 8)
         {
            return "BKSPC";
         }
         if(param1 == 9)
         {
            return "TAB";
         }
         if(param1 == 13)
         {
            return "ENTER";
         }
         if(param1 == 32)
         {
            return "SPACE";
         }
         if(param1 == 16)
         {
            return "SHIFT";
         }
         if(param1 == 17)
         {
            return "CTRL";
         }
         if(param1 == 20)
         {
            return "CAPS";
         }
         if(param1 == 33)
         {
            return "PGUP";
         }
         if(param1 == 34)
         {
            return "PGDN";
         }
         if(param1 == 35)
         {
            return "END";
         }
         if(param1 == 36)
         {
            return "HOME";
         }
         if(param1 == 37)
         {
            return "LEFT";
         }
         if(param1 == 38)
         {
            return "UP";
         }
         if(param1 == 39)
         {
            return "RIGHT";
         }
         if(param1 == 40)
         {
            return "DOWN";
         }
         if(param1 == 45)
         {
            return "INSRT";
         }
         if(param1 == 46)
         {
            return "DEL";
         }
         if(param1 == 96)
         {
            return "NP0";
         }
         if(param1 == 97)
         {
            return "NP1";
         }
         if(param1 == 98)
         {
            return "NP2";
         }
         if(param1 == 99)
         {
            return "NP3";
         }
         if(param1 == 100)
         {
            return "NP4";
         }
         if(param1 == 101)
         {
            return "NP5";
         }
         if(param1 == 102)
         {
            return "NP6";
         }
         if(param1 == 103)
         {
            return "NP7";
         }
         if(param1 == 104)
         {
            return "NP8";
         }
         if(param1 == 105)
         {
            return "NP9";
         }
         if(param1 == 106)
         {
            return "NP *";
         }
         if(param1 == 107)
         {
            return "NP +";
         }
         if(param1 == 109)
         {
            return "NP -";
         }
         if(param1 == 110)
         {
            return "NP .";
         }
         if(param1 == 111)
         {
            return "NP /";
         }
         if(param1 == 144)
         {
            return "NMLCK";
         }
         if(param1 == 145)
         {
            return "SCRLK";
         }
         if(param1 == 19)
         {
            return "PAUSE";
         }
         if(param1 == 188)
         {
            return ",";
         }
         if(param1 == 190)
         {
            return ".";
         }
         if(param1 == 191)
         {
            return "/";
         }
         return "KC " + String(param1);
      }
      
      public static function doesLineIntersectRectangle(param1:Number, param2:Number, param3:Number, param4:Number, param5:Number, param6:Number, param7:Number, param8:Number) : *
      {
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc9_:Number = param5;
         var _loc10_:Number = param7;
         if(param5 > param7)
         {
            _loc9_ = param7;
            _loc10_ = param5;
         }
         if(_loc10_ > param3)
         {
            _loc10_ = param3;
         }
         if(_loc9_ < param1)
         {
            _loc9_ = param1;
         }
         if(_loc9_ > _loc10_)
         {
            return false;
         }
         var _loc11_:Number = param6;
         var _loc12_:Number = param8;
         var _loc13_:Number = param7 - param5;
         if(Math.abs(_loc13_) > 1e-7)
         {
            _loc14_ = (param8 - param6) / _loc13_;
            _loc15_ = param6 - _loc14_ * param5;
            _loc11_ = _loc14_ * _loc9_ + _loc15_;
            _loc12_ = _loc14_ * _loc10_ + _loc15_;
         }
         if(_loc11_ > _loc12_)
         {
            _loc16_ = _loc12_;
            _loc12_ = _loc11_;
            _loc11_ = _loc16_;
         }
         if(_loc12_ > param4)
         {
            _loc12_ = param4;
         }
         if(_loc11_ < param2)
         {
            _loc11_ = param2;
         }
         if(_loc11_ > _loc12_)
         {
            return false;
         }
         return true;
      }
      
      public static function newIntersect(param1:Number, param2:Number, param3:Number, param4:Number, param5:Number, param6:Number, param7:Number, param8:Number) : Boolean
      {
         if(param1 > param5 && param1 < param6 && param3 > param7 && param3 < param8)
         {
            return true;
         }
         if(param2 > param5 && param2 < param6 && param4 > param7 && param4 < param8)
         {
            return true;
         }
         return false;
      }
      
      public static function hypotenuse(param1:Number, param2:Number) : Number
      {
         return Math.sqrt(param1 * param1 + param2 * param2);
      }
      
      public static function roundTo1DP(param1:Number) : Number
      {
         return Math.round(param1 * 10) / 10;
      }
      
      public static function roundTo5DP(param1:Number) : Number
      {
         return Math.round(param1 * 1000) / 1000;
      }
      
      public static function secondsToTimeString(param1:Number) : String
      {
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:String = null;
         var _loc2_:Number = Math.floor(param1 / 3600);
         var _loc3_:Number = Math.floor(param1 % 3600 / 60);
         var _loc4_:Number = param1 % 3600 % 60;
         if(_loc2_ > 0)
         {
            _loc5_ = String(_loc2_) + ":";
         }
         else
         {
            _loc5_ = "";
         }
         if(_loc3_ < 10)
         {
            _loc6_ = "0" + String(_loc3_);
         }
         else
         {
            _loc6_ = String(_loc3_);
         }
         if(_loc4_ < 10)
         {
            _loc7_ = "0" + String(_loc4_);
         }
         else
         {
            _loc7_ = String(_loc4_);
         }
         return _loc5_ + _loc6_ + ":" + _loc7_;
      }
      
      public static function secondsToHourMinsString(param1:Number) : String
      {
         var _loc2_:Number = Math.floor(param1 / 3600);
         var _loc3_:Number = Math.floor(param1 % 3600 / 60);
         return String(String(_loc2_) + "hr" + String(_loc3_) + "m");
      }
      
      public static function levelDataRawToByteArray(param1:LevelDataRaw) : ByteArray
      {
         var _loc2_:ByteArray = new ByteArray();
         _loc2_.writeObject(param1);
         _loc2_.compress();
         return _loc2_;
      }
      
      public static function byteArrayToLevelDataRaw(param1:ByteArray) : LevelDataRaw
      {
         var _loc2_:ByteArray = new ByteArray();
         _loc2_.writeBytes(param1);
         _loc2_.position = 0;
         try
         {
            _loc2_.uncompress();
         }
         catch(e:Error)
         {
         }
         var _loc3_:LevelDataRaw = _loc2_.readObject() as LevelDataRaw;
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.minimalBrickList.length)
         {
            if(_loc3_.minimalBrickList[_loc4_].t == 9)
            {
               _loc3_.minimalBrickList[_loc4_].t = 8;
            }
            _loc4_++;
         }
         var _loc5_:* = 0;
         while(_loc5_ < _loc3_.minimalMediumList.length)
         {
            if(_loc3_.minimalMediumList[_loc5_].t == 2)
            {
               _loc3_.minimalMediumList[_loc5_].t = 1;
            }
            _loc5_++;
         }
         return _loc3_;
      }
      
      public static function anythingToDatabaseString(param1:*) : String
      {
         var _loc4_:String = null;
         var _loc2_:ByteArray = new ByteArray();
         _loc2_.writeObject(param1);
         _loc2_.compress();
         var _loc3_:String = "";
         _loc2_.position = 0;
         var _loc5_:int = 0;
         while(_loc5_ < _loc2_.length)
         {
            _loc4_ = _loc2_.readUnsignedByte().toString(16);
            _loc4_ = _loc4_.length < 2 ? "0" + _loc4_ : _loc4_;
            _loc3_ += _loc4_;
            _loc5_++;
         }
         return _loc3_;
      }
      
      public static function databaseStringToEmblemData(param1:String) : EmblemData
      {
         if(param1 == "" || param1 == ",")
         {
            return new EmblemData();
         }
         var _loc2_:Array = param1.split("");
         var _loc3_:ByteArray = new ByteArray();
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc3_[int(_loc4_ * 0.5)] = "0x" + _loc2_[_loc4_] + _loc2_[_loc4_ + 1];
            _loc4_ += 2;
         }
         _loc3_.position = 0;
         _loc3_.uncompress();
         return _loc3_.readObject();
      }
      
      public static function inBetween(param1:Number, param2:Number, param3:Number) : *
      {
         return Math.max(param1,Math.min(param2,param3));
      }
      
      public static function logarithmicVolume(param1:Number) : Number
      {
         return Math.pow(param1,$volumeexp);
      }
      
      public static function flipBitmapData(param1:BitmapData, param2:String = "x") : BitmapData
      {
         var _loc4_:Matrix = null;
         var _loc3_:BitmapData = new BitmapData(param1.width,param1.height,true,0);
         if(param2 == "x")
         {
            _loc4_ = new Matrix(-1,0,0,1,param1.width,0);
         }
         else
         {
            _loc4_ = new Matrix(1,0,0,-1,0,param1.height);
         }
         _loc3_.draw(param1,_loc4_,null,null,null,true);
         return _loc3_;
      }
      
      public static function inverseOne(param1:Number) : *
      {
         if(param1 < 0)
         {
            return -1 - param1;
         }
         return 1 - param1;
      }
      
      public static function removeDuplicates(param1:Array) : Array
      {
         var _loc3_:uint = 0;
         var _loc4_:uint = 0;
         var _loc2_:Array = new Array();
         _loc3_ = 0;
         loop0:
         for(; _loc3_ < param1.length; _loc3_++)
         {
            _loc4_ = 0;
            while(_loc4_ < _loc2_.length)
            {
               if((param1[_loc3_] as Point).equals(_loc2_[_loc4_]))
               {
                  continue loop0;
               }
               _loc4_++;
            }
            _loc2_.push(param1[_loc3_]);
         }
         return _loc2_;
      }
      
      public static function isThisTheHighestValueInArray(param1:Number, param2:Array) : Boolean
      {
         var _loc3_:Number = 0;
         var _loc4_:* = 0;
         while(_loc4_ < param2.length)
         {
            if(_loc4_ != param1 && param2[_loc4_] > _loc3_)
            {
               _loc3_ = Number(param2[_loc4_]);
            }
            _loc4_++;
         }
         if(param2[param1] > _loc3_)
         {
            return true;
         }
         return false;
      }
      
      public static function drawCircleSegment(param1:Graphics, param2:Point, param3:Number, param4:Number, param5:Number, param6:Number = 1, param7:Number = 1, param8:Boolean = true) : void
      {
         var _loc16_:Number = NaN;
         var _loc17_:Number = NaN;
         var _loc18_:Number = NaN;
         var _loc19_:Number = NaN;
         var _loc20_:Number = NaN;
         var _loc9_:Number = param2.x;
         var _loc10_:Number = param2.y;
         if(param8)
         {
            param1.beginFill(0);
            param1.moveTo(_loc9_ + Math.cos(param3) * param5 * param6,_loc10_ + Math.sin(param3) * param5 * param7);
         }
         var _loc12_:Number = (param4 - param3) / 8;
         var _loc13_:Number = param3;
         var _loc14_:Number = param5 / Math.cos(_loc12_ / 2);
         var _loc15_:int = 0;
         while(_loc15_ < 8)
         {
            _loc13_ += _loc12_;
            _loc16_ = _loc13_ - _loc12_ / 2;
            _loc17_ = _loc9_ + Math.cos(_loc16_) * (_loc14_ * param6);
            _loc18_ = _loc10_ + Math.sin(_loc16_) * (_loc14_ * param7);
            _loc19_ = _loc9_ + Math.cos(_loc13_) * param5 * param6;
            _loc20_ = _loc10_ + Math.sin(_loc13_) * param5 * param7;
            param1.curveTo(_loc17_,_loc18_,_loc19_,_loc20_);
            _loc15_++;
         }
      }
      
      public static function drawSegment(param1:Graphics, param2:Number, param3:Number, param4:Number, param5:Number, param6:Number, param7:Number = 10) : void
      {
         var _loc8_:Number = Math.PI / 180;
         param5 *= _loc8_;
         param6 *= _loc8_;
         param7 *= _loc8_;
         param1.beginFill(1973790);
         param1.moveTo(param2,param3);
         var _loc9_:Number = param5;
         while(_loc9_ < param6)
         {
            param1.lineTo(param2 + param4 * Math.cos(_loc9_),param3 + param4 * Math.sin(_loc9_));
            _loc9_ += Math.min(param7,param6 - _loc9_);
         }
         param1.lineTo(param2 + param4 * Math.cos(param6),param3 + param4 * Math.sin(param6));
         param1.lineTo(param2,param3);
      }
      
      public static function numberToCommaString(param1:Number) : String
      {
         return String(param1).replace(/\d{1,3}(?=(\d{3})+(?!\d))/g,"$&,");
      }
      
      public static function phpUnescape(param1:String) : String
      {
         param1 = unescape(param1);
         param1 = param1.split("\\r").join("\r");
         param1 = param1.split("\\\'").join("\'");
         return param1.split("\\").join("");
      }
   }
}

