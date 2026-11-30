// Readable reference copy - original obfuscated name: projectiles.§_-7r§
package projectiles
{
   import levels.LevelData;
   import flash.display.BitmapData;
   import flash.geom.Point;
   
   public class ProjectilePlasma extends Projectile
   {
      
      public static var $startVelocity:Number = 16;
      
      public static var gravityScale:Number = 0;
      
      public static var drag:Number = 0;
      
      public static var collisionSize:Number = 3;
      
      public static var graphicData:BitmapData = new BitmapPlasmaProjectile();
      
      public static var wallHitSound:Class = electricHit1;
      
      public static var $championHitSound:Class = electricHit1;
      
      public static var $stayTime:Number = 2000;
      
      public static var canBounce:Boolean = false;
      
      public static var darkLightingGraphic:Boolean = false;
      
      public function ProjectilePlasma(param1:LevelData, param2:Array, param3:Number, param4:Point, param5:Number, param6:Number, param7:Number, param8:Class, param9:Number = 0)
      {
         super();
         levelModel = param1;
         _championArray = param2;
         _id = param3;
         startPosition = param4;
         launchAngle = param5;
         _shooterID = param6;
         _shooterTeam = param7;
         _shooterWeaponType = param8;
         launchSpeed = $startVelocity + param9;
         gravityMultiplier = gravityScale;
         _drag = drag;
         _colBoxSize = collisionSize;
         projectileBitmapData = graphicData;
         _wallHitSound = wallHitSound;
         lifetimeMs = $stayTime;
         bounces = canBounce;
         useDarkLightingGraphic = darkLightingGraphic;
         initProjectile();
      }
   }
}

