// Readable reference copy - original obfuscated name: weapons.WD_RocketLauncher2
package weapons
{
   import flash.geom.Point;
   import particles.MuzzleParticleStandard;
   import projectiles.ProjectileBottleRocket;
   
   public class WD_RocketLauncher2
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "Bottle Rockets";
      
      public static var $dbName:String = "RocketLauncher2";
      
      public static var $projectileType:Class = ProjectileBottleRocket;
      
      public static var $fireRateDelay:Number = 1000;
      
      public static var $spread:Number = 5 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 1;
      
      public static var $shotsPerMag:Number = 3;
      
      public static var $reloadTime:Number = 2000;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 5 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 0;
      
      public static var $automatic:Boolean = true;
      
      public static var $fireSound:* = null;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,30,1)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var $areaHitEffects:Array = [new AreaHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,75,1,72,true)];
      
      public static var $areaGibPower:Number = 1;
      
      public static var $continuous:Boolean = false;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(5,10);
      
      public static var $mobility:Number = 1.1;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticleStandard;
      
      public static var $matchCurrencyCost:Number = 1000;
      
      public static var $icon:Class = WI_RocketLauncher2;
      
      public static var $group:String = WeaponGroups.SPECIAL;
      
      public static var $fireType:String = "projectile";
      
      public static var $wallDamage:Number = 12;
      
      public static var $killReward:Number = 200;
      
      public static var $cameraImpulse:Number = 0;
      
      public function WD_RocketLauncher2()
      {
         super();
      }
   }
}

