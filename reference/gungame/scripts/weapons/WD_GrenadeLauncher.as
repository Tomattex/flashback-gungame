// Readable reference copy - original obfuscated name: weapons.§_-Ri§
package weapons
{
   import flash.geom.Point;
   import particles.MuzzleParticleStandard;
   import projectiles.ProjectileGrenade;
   
   public class WD_GrenadeLauncher
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "Grenade Launcher";
      
      public static var $dbName:String = "GrenadeLauncher";
      
      public static var $projectileType:Class = ProjectileGrenade;
      
      public static var $fireRateDelay:Number = 800;
      
      public static var $spread:Number = 4 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 1;
      
      public static var $shotsPerMag:Number = 5;
      
      public static var $reloadTime:Number = 3000;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 3 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 4;
      
      public static var $automatic:Boolean = true;
      
      public static var $fireSound:* = SoundGrenadeLauncherFire;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,50,1)];
      
      public static var $areaHitEffects:Array = [new AreaHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,50,1,72,true)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var $areaGibPower:Number = 0.9;
      
      public static var $continuous:Boolean = false;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(17,17);
      
      public static var $mobility:Number = 0.85;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticleStandard;
      
      public static var $matchCurrencyCost:Number = 1500;
      
      public static var $icon:Class = WI_RocketLauncher1;
      
      public static var $group:String = WeaponGroups.SPECIAL;
      
      public static var $fireType:String = "projectile";
      
      public static var $wallDamage:Number = 0;
      
      public static var $killReward:Number = 75;
      
      public static var $cameraImpulse:Number = 4;
      
      public function WD_GrenadeLauncher()
      {
         super();
      }
   }
}

