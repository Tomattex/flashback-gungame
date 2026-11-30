// Readable reference copy - original obfuscated name: projectiles.§_-Mk§
package projectiles
{
   import levels.LevelData;
   import flash.display.BitmapData;
   import flash.geom.Point;
   import particles.ParticleFlareTrail;
   
   public class ProjectileFlare extends Projectile
   {
      
      public static var $startVelocity:Number = 22;
      
      public static var gravityScale:Number = 0.2;
      
      public static var drag:Number = 0;
      
      public static var collisionSize:Number = 2;
      
      public static var trailParticleClass:Class = ParticleFlareTrail;
      
      public static var $championHitSound:Class = kevlar4;
      
      public static var graphicData:BitmapData = new BitmapFlareProjectile();
      
      public static var $stayTime:Number = 2000;
      
      public static var canBounce:Boolean = false;
      
      public static var darkLightingGraphic:Boolean = false;
      
      public function ProjectileFlare(param1:LevelData, param2:Array, param3:Number, param4:Point, param5:Number, param6:Number, param7:Number, param8:Class, param9:Number = 0)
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
         useDarkLightingGraphic = darkLightingGraphic;
         initProjectile();
      }
   }
}

