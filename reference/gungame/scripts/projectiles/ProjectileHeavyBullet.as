// Readable reference copy - original obfuscated name: projectiles.§_-D8§
package projectiles
{
   import levels.LevelData;
   import flash.display.BitmapData;
   import flash.geom.Point;
   
   public class ProjectileHeavyBullet extends Projectile
   {
      
      public static var $startVelocity:Number = 45;
      
      public static var gravityScale:Number = 0.1;
      
      public static var drag:Number = 0.01;
      
      public static var collisionSize:Number = 3;
      
      public static var $championHitSound:Class = kevlar4;
      
      public static var $stayTime:Number = 1000;
      
      public static var graphicData:BitmapData = new BitmapAK47Tracer();
      
      public static var canBounce:Boolean = false;
      
      public static var darkLightingGraphic:Boolean = true;
      
      public function ProjectileHeavyBullet(param1:LevelData, param2:Array, param3:Number, param4:Point, param5:Number, param6:Number, param7:Number, param8:Class, param9:Number = 0)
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
         lifetimeMs = $stayTime;
         bounces = canBounce;
         useDarkLightingGraphic = darkLightingGraphic;
         initProjectile();
      }
   }
}

