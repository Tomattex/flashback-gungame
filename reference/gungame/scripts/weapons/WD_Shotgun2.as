// Readable reference copy - original obfuscated name: weapons.WD_Shotgun2
package weapons
{
   import flash.geom.Point;
   import particles.MuzzleParticleShotgun;
   import projectiles.ProjectileEnforcerPellet;
   
   public class WD_Shotgun2
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "Enforcer";
      
      public static var $dbName:String = "Shotgun2";
      
      public static var $projectileType:Class = ProjectileEnforcerPellet;
      
      public static var $fireRateDelay:Number = 700;
      
      public static var $spread:Number = 1 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 4;
      
      public static var $shotsPerMag:Number = 7;
      
      public static var $reloadTime:Number = 1400;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 10 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 5;
      
      public static var $automatic:Boolean = false;
      
      public static var $fireSound:* = shotgun2Sound;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,10,1)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var groundHitEffects:Array = [];
      
      public static var $areaHitEffects:Array = [];
      
      public static var $continuous:Boolean = false;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(17,17);
      
      public static var $mobility:Number = 1;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticleShotgun;
      
      public static var $matchCurrencyCost:Number = 500;
      
      public static var $icon:Class = WI_Shotgun2;
      
      public static var $group:String = WeaponGroups.SHOTGUN;
      
      public static var $fireType:String = "projectile";
      
      public static var $wallDamage:Number = 3;
      
      public static var $killReward:Number = 125;
      
      public static var $cameraImpulse:Number = 5;
      
      public function WD_Shotgun2()
      {
         super();
      }
   }
}

