// Readable reference copy - original obfuscated name: projectiles.§_-W4§
package projectiles
{
   import levels.LevelData;
   import flash.display.BitmapData;
   import flash.geom.Point;
   import particles.ParticleWall;
   
   public class ProjectileEnforcerPellet extends Projectile
   {
      
      public static var $startVelocity:Number = 32;
      
      public static var gravityScale:Number = 0.1;
      
      public static var drag:Number = 0.01;
      
      public static var collisionSize:Number = 2;
      
      public static var graphicData:BitmapData = new BitmapBulletTracer();
      
      public static var wallParticles:Class = ParticleWall;
      
      public static var $championHitSound:Class = kevlar4;
      
      public static var $stayTime:Number = 900;
      
      public static var canBounce:Boolean = false;
      
      public static var darkLightingGraphic:Boolean = true;
      
      public function ProjectileEnforcerPellet(param1:LevelData, param2:Array, param3:Number, param4:Point, param5:Number, param6:Number, param7:Number, param8:Class, param9:Number = 0)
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

