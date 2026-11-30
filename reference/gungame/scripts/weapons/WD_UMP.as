// Readable reference copy - original obfuscated name: weapons.§_-TJ§
package weapons
{
   import flash.geom.Point;
   import particles.MuzzleParticleStandard;
   import projectiles.ProjectileBullet;
   
   public class WD_UMP
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "MP5";
      
      public static var $dbName:String = "UMP";
      
      public static var $projectileType:Class = ProjectileBullet;
      
      public static var $fireRateDelay:Number = 90;
      
      public static var $spread:Number = 5 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 1;
      
      public static var $shotsPerMag:Number = 26;
      
      public static var $reloadTime:Number = 1500;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 15 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 3;
      
      public static var $automatic:Boolean = true;
      
      public static var $fireSound:* = machineGunShot2;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,15,1)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var groundHitEffects:Array = [];
      
      public static var $areaHitEffects:Array = [];
      
      public static var $continuous:Boolean = true;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(10,10);
      
      public static var $mobility:Number = 1;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticleStandard;
      
      public static var $matchCurrencyCost:Number = 600;
      
      public static var $icon:Class = IconMP5;
      
      public static var $group:String = WeaponGroups.AUTOMATIC_RIFLE;
      
      public static var $fireType:String = "projectile";
      
      public static var $wallDamage:Number = 5;
      
      public static var $killReward:Number = 75;
      
      public static var $cameraImpulse:Number = 3;
      
      public function WD_UMP()
      {
         super();
      }
   }
}

