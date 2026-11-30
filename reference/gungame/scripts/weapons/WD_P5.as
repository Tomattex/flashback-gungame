// Readable reference copy - original obfuscated name: weapons.WD_P5
package weapons
{
   import flash.geom.Point;
   import particles.MuzzleParticleStandard;
   import projectiles.ProjectileFlare;
   
   public class WD_P5
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "Flare Gun";
      
      public static var $dbName:String = "P5";
      
      public static var $projectileType:Class = ProjectileFlare;
      
      public static var $fireRateDelay:Number = 2000;
      
      public static var $spread:Number = 5 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 1;
      
      public static var $shotsPerMag:Number = Infinity;
      
      public static var $reloadTime:Number = 2000;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 3 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 0;
      
      public static var $automatic:Boolean = false;
      
      public static var $fireSound:* = SoundFlareGunFire;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,50,1)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var groundHitEffects:Array = [];
      
      public static var $areaHitEffects:Array = [];
      
      public static var $continuous:Boolean = false;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(17,17);
      
      public static var $mobility:Number = 1.1;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticleStandard;
      
      public static var $matchCurrencyCost:Number = 600;
      
      public static var $icon:Class = WI_P5;
      
      public static var $group:String = WeaponGroups.PISTOL;
      
      public static var $fireType:String = "projectile";
      
      public static var $wallDamage:Number = 5;
      
      public static var $killReward:Number = 300;
      
      public static var $cameraImpulse:Number = 2;
      
      public function WD_P5()
      {
         super();
      }
   }
}

