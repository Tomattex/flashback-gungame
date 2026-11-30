// Readable reference copy - original obfuscated name: weapons.§_-at§
package weapons
{
   import flash.geom.Point;
   import particles.MuzzleParticleStandard;
   import projectiles.ProjectileBloodSucker;
   
   public class WD_BloodSucker
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "Blood Sucker";
      
      public static var $dbName:String = "BloodSucker";
      
      public static var $projectileType:Class = ProjectileBloodSucker;
      
      public static var $fireRateDelay:Number = 130;
      
      public static var $spread:Number = 5 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 1;
      
      public static var $shotsPerMag:Number = 30;
      
      public static var $reloadTime:Number = 1500;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 6 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 3;
      
      public static var $automatic:Boolean = true;
      
      public static var $fireSound:* = SoundBloodSuckerFire;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,15,1)];
      
      public static var $ownChampionHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,-1,1)];
      
      public static var groundHitEffects:Array = [];
      
      public static var $areaHitEffects:Array = [];
      
      public static var $continuous:Boolean = true;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(10,10);
      
      public static var $mobility:Number = 1.05;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticleStandard;
      
      public static var $matchCurrencyCost:Number = 900;
      
      public static var $icon:Class = IconBloodSucker;
      
      public static var $group:String = WeaponGroups.AUTOMATIC_RIFLE;
      
      public static var $fireType:String = "projectile";
      
      public static var $wallDamage:Number = 3;
      
      public static var $killReward:Number = 125;
      
      public static var $cameraImpulse:Number = 3;
      
      public static var $description:String = "Heals the wielder for 1hp per hit";
      
      public function WD_BloodSucker()
      {
         super();
      }
   }
}

