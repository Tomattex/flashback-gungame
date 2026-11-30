// Readable reference copy - original obfuscated name: weapons.WD_AK47
package weapons
{
   import flash.geom.Point;
   import particles.MuzzleParticleStandard;
   import projectiles.ProjectileHeavyBullet;
   
   public class WD_AK47
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "AK47";
      
      public static var $dbName:String = "AK47";
      
      public static var $projectileType:Class = ProjectileHeavyBullet;
      
      public static var $fireRateDelay:Number = 85;
      
      public static var $spread:Number = 5 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 1;
      
      public static var $shotsPerMag:Number = 30;
      
      public static var $reloadTime:Number = 2500;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 2 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 2;
      
      public static var $automatic:Boolean = true;
      
      public static var $fireSound:* = SoundAK47Fire;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,15,1)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var groundHitEffects:Array = [];
      
      public static var $areaHitEffects:Array = [];
      
      public static var $continuous:Boolean = true;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(17,17);
      
      public static var $mobility:Number = 0.8;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticleStandard;
      
      public static var $matchCurrencyCost:Number = 2500;
      
      public static var $icon:Class = WI_AK47;
      
      public static var $group:String = WeaponGroups.AUTOMATIC_RIFLE;
      
      public static var $fireType:String = "projectile";
      
      public static var $wallDamage:Number = 7;
      
      public static var $killReward:Number = 50;
      
      public static var $cameraImpulse:Number = 3;
      
      public function WD_AK47()
      {
         super();
      }
   }
}

