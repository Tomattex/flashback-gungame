// Readable reference copy - original obfuscated name: weapons.§_-2e§
package weapons
{
   import flash.geom.Point;
   import particles.MuzzleParticlePlasma;
   import projectiles.ProjectilePlasma;
   
   public class WD_PlasmaRifle
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "Plasma Rifle";
      
      public static var $dbName:String = "PlasmaRifle";
      
      public static var $projectileType:Class = ProjectilePlasma;
      
      public static var $fireRateDelay:Number = 130;
      
      public static var $spread:Number = 1 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 1;
      
      public static var $shotsPerMag:Number = 20;
      
      public static var $reloadTime:Number = 1500;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 3 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 0;
      
      public static var $automatic:Boolean = true;
      
      public static var $fireSound:* = laserCannon2;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,35,1)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var groundHitEffects:Array = [];
      
      public static var $areaHitEffects:Array = [];
      
      public static var $continuous:Boolean = true;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(17,17);
      
      public static var $mobility:Number = 0.85;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticlePlasma;
      
      public static var $matchCurrencyCost:Number = 1000;
      
      public static var $icon:Class = IconPlasmaRifle;
      
      public static var $group:String = WeaponGroups.AUTOMATIC_RIFLE;
      
      public static var $fireType:String = "projectile";
      
      public static var $wallDamage:Number = 7;
      
      public static var $killReward:Number = 75;
      
      public static var $cameraImpulse:Number = 3;
      
      public function WD_PlasmaRifle()
      {
         super();
      }
   }
}

