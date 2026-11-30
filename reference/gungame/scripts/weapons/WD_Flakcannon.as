// Readable reference copy - original obfuscated name: weapons.§_-ZQ§
package weapons
{
   import flash.geom.Point;
   import particles.MuzzleParticleShotgun;
   import projectiles.ProjectileFlak;
   
   public class WD_Flakcannon
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "Flak Cannon";
      
      public static var $dbName:String = "Flakcannon";
      
      public static var $projectileType:Class = ProjectileFlak;
      
      public static var $fireRateDelay:Number = 500;
      
      public static var $spread:Number = 4 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 6;
      
      public static var $shotsPerMag:Number = 5;
      
      public static var $reloadTime:Number = 1500;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 4 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 12;
      
      public static var $automatic:Boolean = false;
      
      public static var $fireSound:* = SoundFlakCannonFire;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,12,1)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var groundHitEffects:Array = [];
      
      public static var $areaHitEffects:Array = [];
      
      public static var $continuous:Boolean = false;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(12,12);
      
      public static var $mobility:Number = 0.95;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticleShotgun;
      
      public static var $matchCurrencyCost:Number = 800;
      
      public static var $icon:Class = IconFlakCannon;
      
      public static var $group:String = WeaponGroups.SHOTGUN;
      
      public static var $fireType:String = "projectile";
      
      public static var $wallDamage:Number = 0;
      
      public static var $killReward:Number = 100;
      
      public static var $cameraImpulse:Number = 5;
      
      public function WD_Flakcannon()
      {
         super();
      }
   }
}

