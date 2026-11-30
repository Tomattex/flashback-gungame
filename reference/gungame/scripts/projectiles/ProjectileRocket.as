// Readable reference copy - original obfuscated name: projectiles.§_-Z0§
package projectiles
{
   import levels.LevelData;
   import flash.display.BitmapData;
   import flash.geom.Point;
   import particles.ParticleRocketTrail;
   
   public class ProjectileRocket extends Projectile
   {
      
      public static var $startVelocity:Number = 10;
      
      public static var gravityScale:Number = 0.1;
      
      public static var drag:Number = -0.05;
      
      public static var collisionSize:Number = 4;
      
      public static var trailParticleClass:Class = ParticleRocketTrail;
      
      public static var wallHitSound:Class = SoundRocketExplosion;
      
      public static var $championHitSound:Class = SoundRocketExplosion;
      
      public static var graphicData:BitmapData = new BitmapRocketProjectile();
      
      public static var $stayTime:Number = 3000;
      
      public static var maxSpeed:Number = 60;
      
      public static var canBounce:Boolean = false;
      
      public static var darkLightingGraphic:Boolean = false;
      
      public function ProjectileRocket(param1:LevelData, param2:Array, param3:Number, param4:Point, param5:Number, param6:Number, param7:Number, param8:Class, param9:Number = 0)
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
         accelerationSpeedCap = maxSpeed;
         trailParticles = trailParticleClass;
         _wallHitSound = wallHitSound;
         _championHitSound = $championHitSound;
         projectileBitmapData = graphicData;
         lifetimeMs = $stayTime;
         bounces = canBounce;
         useDarkLightingGraphic = darkLightingGraphic;
         initProjectile();
      }
   }
}

