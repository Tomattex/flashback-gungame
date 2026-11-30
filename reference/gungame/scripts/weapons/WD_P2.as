// Readable reference copy - original obfuscated name: weapons.WD_P2
package weapons
{
   import flash.geom.Point;
   import particles.MuzzleParticleStandard;
   import projectiles.ProjectileHeavyBullet;
   
   public class WD_P2
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "Desert Eagle";
      
      public static var $dbName:String = "P2";
      
      public static var $projectileType:Class = ProjectileHeavyBullet;
      
      public static var $fireRateDelay:Number = 350;
      
      public static var $spread:Number = 5 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 1;
      
      public static var $shotsPerMag:Number = 7;
      
      public static var $reloadTime:Number = 1500;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 2 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 3;
      
      public static var $automatic:Boolean = false;
      
      public static var $fireSound:* = SoundDesertEagleFire;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,45,1)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var groundHitEffects:Array = [];
      
      public static var $areaHitEffects:Array = [];
      
      public static var $continuous:Boolean = false;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(17,17);
      
      public static var $mobility:Number = 1.1;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticleStandard;
      
      public static var $matchCurrencyCost:Number = 450;
      
      public static var $icon:Class = WI_P2;
      
      public static var $group:String = WeaponGroups.PISTOL;
      
      public static var $fireType:String = "projectile";
      
      public static var $wallDamage:Number = 7;
      
      public static var $killReward:Number = 150;
      
      public static var $cameraImpulse:Number = 4;
      
      public function WD_P2()
      {
         super();
      }
   }
}

