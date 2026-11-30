// Readable reference copy - original obfuscated name: §_-Zb§.§_-Q5§
package gameutils
{
   import beams.*;
   import flash.utils.getQualifiedClassName;
   import projectiles.*;
   import weapons.*;
   
   public class NetDataCodec
   {
      
      public function NetDataCodec()
      {
         super();
      }
      
      public static function radianTo10Bytes(param1:Number) : Array
      {
         var _loc2_:Array = new Array();
         param1 *= 100;
         param1 += 314;
         param1 = Math.round(param1);
         var _loc3_:String = uint(param1).toString(2);
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc2_.push(Boolean(Number(_loc3_.charAt(_loc4_))));
            _loc4_++;
         }
         while(_loc2_.length < 10)
         {
            _loc2_.unshift(false);
         }
         return _loc2_;
      }
      
      public static function Bytes10ToRadian(param1:Array) : Number
      {
         var _loc2_:String = "";
         var _loc3_:* = 0;
         while(_loc3_ < param1.length)
         {
            _loc2_ += String(Number(param1[_loc3_]));
            _loc3_++;
         }
         var _loc4_:Number = parseInt(_loc2_,2);
         _loc4_ = _loc4_ - 314;
         return _loc4_ / 100;
      }
      
      public static function numberToFixedInt(param1:Number) : int
      {
         param1 += 100;
         param1 *= 100;
         param1 = Math.round(param1);
         return int(param1);
      }
      
      public static function fixedIntToNumber(param1:int) : Number
      {
         var _loc2_:Number = param1;
         _loc2_ /= 100;
         return _loc2_ - 100;
      }
      
      public static function IntTo9Bytes(param1:int) : Array
      {
         var _loc2_:Array = new Array();
         var _loc3_:String = uint(param1).toString(2);
         var _loc4_:* = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc2_.push(Boolean(Number(_loc3_.charAt(_loc4_))));
            _loc4_++;
         }
         while(_loc2_.length < 9)
         {
            _loc2_.unshift(false);
         }
         return _loc2_;
      }
      
      public static function Bytes9ToInt(param1:Array) : int
      {
         var _loc2_:String = "";
         var _loc3_:* = 0;
         while(_loc3_ < param1.length)
         {
            _loc2_ += String(Number(param1[_loc3_]));
            _loc3_++;
         }
         return parseInt(_loc2_,2);
      }
      
      public static function boolArrayToInt(param1:Array) : int
      {
         var _loc2_:String = "";
         var _loc3_:* = 0;
         while(_loc3_ < param1.length)
         {
            _loc2_ += String(Number(param1[_loc3_]));
            _loc3_++;
         }
         _loc2_ = "1" + _loc2_;
         return int(parseInt(_loc2_,2));
      }
      
      public static function intToBoolArray(param1:int) : Array
      {
         var _loc2_:String = uint(param1).toString(2);
         _loc2_ = _loc2_.substr(1);
         var _loc3_:Array = new Array();
         var _loc4_:* = 0;
         while(_loc4_ < _loc2_.length)
         {
            _loc3_.push(Boolean(Number(_loc2_.charAt(_loc4_))));
            _loc4_++;
         }
         return _loc3_;
      }
      
      public static function projectileCodeToProjectile(param1:Number) : Class
      {
         switch(param1)
         {
            case 0:
               return ProjectileBloodSucker;
            case 1:
               return ProjectileBottleRocket;
            case 2:
               return ProjectileCrossbowBolt;
            case 3:
               return ProjectileHeavyBullet;
            case 4:
               return ProjectileDoomRocket;
            case 5:
               return ProjectileFlak;
            case 6:
               return ProjectileFlare;
            case 7:
            case 8:
               return ProjectilePlasma;
            case 9:
               return ProjectileRocket;
            case 10:
               return ProjectileBullet;
            case 11:
               return ProjectileEnforcerPellet;
            case 12:
               return BeamLightning;
            case 13:
               return BeamRailgun;
            case 14:
               return BeamShockRifle;
            case 15:
               return BeamPhaser;
            default:
               throw new Error("ERROR! Projectile code " + param1 + " doesn\'t correspond to known projectile!");
         }
      }
      
      public static function projectileToProjectileCode(param1:Class) : Number
      {
         switch(param1)
         {
            case ProjectileBloodSucker:
               return 0;
            case ProjectileBottleRocket:
               return 1;
            case ProjectileCrossbowBolt:
               return 2;
            case ProjectileHeavyBullet:
               return 3;
            case ProjectileDoomRocket:
               return 4;
            case ProjectileFlak:
               return 5;
            case ProjectileFlare:
               return 6;
            case ProjectileGrenade:
               return 7;
            case ProjectilePlasma:
               return 8;
            case ProjectileRocket:
               return 9;
            case ProjectileBullet:
               return 10;
            case ProjectileEnforcerPellet:
               return 11;
            case BeamLightning:
               return 12;
            case BeamRailgun:
               return 13;
            case BeamShockRifle:
               return 14;
            case BeamPhaser:
               return 15;
            default:
               throw new Error("ERROR! Projectile class " + getQualifiedClassName(param1) + " doesn\'t correspond to known projectile id!");
         }
      }
      
      public static function weaponCodeToWeapon(param1:Number) : Class
      {
         switch(param1)
         {
            case 0:
               return WD_AK47;
            case 1:
               return WD_BloodSucker;
            case 2:
               return WD_Crossbow;
            case 3:
               return WD_DoomLauncher;
            case 4:
               return WD_Flakcannon;
            case 5:
               return WD_GrenadeLauncher;
            case 6:
               return WD_LG;
            case 7:
               return WD_NoWeapon;
            case 8:
               return WD_P1;
            case 9:
               return WD_P2;
            case 10:
               return WD_P3;
            case 11:
               return WD_P4;
            case 12:
               return WD_P5;
            case 13:
               return WD_PlasmaRifle;
            case 14:
               return WD_Railgun;
            case 15:
               return WD_RocketLauncher1;
            case 16:
               return WD_RocketLauncher2;
            case 17:
               return WD_ShockRifle;
            case 18:
               return WD_Shotgun1;
            case 19:
               return WD_Shotgun2;
            case 20:
               return WD_UMP;
            case 21:
               return WD_Phaser;
            default:
               throw new Error("ERROR! Weapon code " + param1 + " doesn\'t correspond to known weapon!");
         }
      }
      
      public static function weaponToWeaponCode(param1:Class) : Number
      {
         switch(param1)
         {
            case WD_AK47:
               return 0;
            case WD_BloodSucker:
               return 1;
            case WD_Crossbow:
               return 2;
            case WD_DoomLauncher:
               return 3;
            case WD_Flakcannon:
               return 4;
            case WD_GrenadeLauncher:
               return 5;
            case WD_LG:
               return 6;
            case WD_NoWeapon:
               return 7;
            case WD_P1:
               return 8;
            case WD_P2:
               return 9;
            case WD_P3:
               return 10;
            case WD_P4:
               return 11;
            case WD_P5:
               return 12;
            case WD_PlasmaRifle:
               return 13;
            case WD_Railgun:
               return 14;
            case WD_RocketLauncher1:
               return 15;
            case WD_RocketLauncher2:
               return 16;
            case WD_ShockRifle:
               return 17;
            case WD_Shotgun1:
               return 18;
            case WD_Shotgun2:
               return 19;
            case WD_UMP:
               return 20;
            case WD_Phaser:
               return 21;
            default:
               throw new Error("ERROR! weapon class " + getQualifiedClassName(param1) + " doesn\'t correspond to known weapon id!");
         }
      }
   }
}

