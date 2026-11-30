// Readable reference copy - original obfuscated name: weapons.WD_P4
package weapons
{
   import flash.geom.Point;
   import particles.MuzzleParticleStandard;
   import projectiles.ProjectileBullet;
   
   public class WD_P4
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "Glock 17";
      
      public static var $dbName:String = "P4";
      
      public static var $projectileType:Class = ProjectileBullet;
      
      public static var $fireRateDelay:Number = 100;
      
      public static var $spread:Number = 5 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 1;
      
      public static var $shotsPerMag:Number = 17;
      
      public static var $reloadTime:Number = 1600;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 4 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 0;
      
      public static var $automatic:Boolean = false;
      
      public static var $fireSound:* = gunShot2;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,20,1)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var groundHitEffects:Array = [];
      
      public static var $areaHitEffects:Array = [];
      
      public static var $continuous:Boolean = false;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(17,17);
      
      public static var $mobility:Number = 1.2;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticleStandard;
      
      public static var $matchCurrencyCost:Number = 300;
      
      public static var $icon:Class = WI_P4;
      
      public static var $group:String = WeaponGroups.PISTOL;
      
      public static var $fireType:String = "projectile";
      
      public static var $wallDamage:Number = 6;
      
      public static var $killReward:Number = 175;
      
      public static var $cameraImpulse:Number = 3;
      
      public function WD_P4()
      {
         super();
      }
   }
}

