// Readable reference copy - original obfuscated name: projectiles.§_-3Z§
package projectiles
{
   import levels.LevelData;
   import flash.display.BitmapData;
   import flash.geom.Point;
   import particles.ParticleGrenade1;
   
   public class ProjectileGrenade extends Projectile
   {
      
      public static var $startVelocity:Number = 17;
      
      public static var gravityScale:Number = 0.3;
      
      public static var drag:Number = 0.01;
      
      public static var collisionSize:Number = 4;
      
      public static var $championHitSound:Class = SoundRocketExplosion;
      
      public static var wallHitSound:Class = SoundGrenadeBounce;
      
      public static var trailParticleClass:Class = ParticleGrenade1;
      
      public static var $stayTime:Number = 3000;
      
      public static var graphicData:BitmapData = new grenade1GraphicData();
      
      public static var canBounce:Boolean = true;
      
      public static var bounceFrictionStatic:Number = 0.95;
      
      public static var explodeOnExpiry:Boolean = true;
      
      public static var darkLightingGraphic:Boolean = false;
      
      public function ProjectileGrenade(param1:LevelData, param2:Array, param3:Number, param4:Point, param5:Number, param6:Number, param7:Number, param8:Class, param9:Number = 0)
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
         trailParticles = trailParticleClass;
         projectileBitmapData = graphicData;
         lifetimeMs = $stayTime;
         bounces = canBounce;
         bounceFriction = bounceFrictionStatic;
         explodesOnExpiry = explodeOnExpiry;
         _championHitSound = $championHitSound;
         _wallHitSound = wallHitSound;
         useDarkLightingGraphic = darkLightingGraphic;
         initProjectile();
      }
   }
}

