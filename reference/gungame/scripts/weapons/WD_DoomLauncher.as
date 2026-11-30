// Readable reference copy - original obfuscated name: weapons.§_-L9§
package weapons
{
   import flash.geom.Point;
   import particles.MuzzleParticleStandard;
   import projectiles.ProjectileDoomRocket;
   
   public class WD_DoomLauncher
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "Doom Launcher";
      
      public static var $dbName:String = "DoomLauncher";
      
      public static var $projectileType:Class = ProjectileDoomRocket;
      
      public static var $fireRateDelay:Number = 200;
      
      public static var $spread:Number = 5 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 1;
      
      public static var $shotsPerMag:Number = Infinity;
      
      public static var $reloadTime:Number = 1000;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 2 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 3;
      
      public static var $automatic:Boolean = true;
      
      public static var $fireSound:* = SoundRocketLauncherFire;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,10,1)];
      
      public static var $areaHitEffects:Array = [new AreaHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,100,1,72,true)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var $areaGibPower:Number = 20;
      
      public static var $continuous:Boolean = true;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(17,17);
      
      public static var $mobility:Number = 0.8;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticleStandard;
      
      public static var $matchCurrencyCost:Number = 0;
      
      public static var $icon:Class = WI_RocketLauncher1;
      
      public static var $group:String = WeaponGroups.SPECIAL;
      
      public static var $fireType:String = "projectile";
      
      public static var $wallDamage:Number = 50;
      
      public static var $killReward:Number = 50;
      
      public static var $cameraImpulse:Number = 3;
      
      public function WD_DoomLauncher()
      {
         super();
      }
   }
}

