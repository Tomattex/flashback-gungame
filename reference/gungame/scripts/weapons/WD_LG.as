// Readable reference copy - original obfuscated name: weapons.§_-1§
package weapons
{
   import beams.BeamLightning;
   import flash.geom.Point;
   import particles.MuzzleParticleLightning;
   
   public class WD_LG
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "Lightning Gun";
      
      public static var $dbName:String = "LG";
      
      public static var $projectileType:Class = BeamLightning;
      
      public static var $fireRateDelay:Number = 60;
      
      public static var $spread:Number = 5 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 1;
      
      public static var $shotsPerMag:Number = 50;
      
      public static var $reloadTime:Number = 2000;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 0 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 0;
      
      public static var $automatic:Boolean = true;
      
      public static var $fireSound:* = lightningLoop;
      
      public static var $fireSoundContinuous:Boolean = true;
      
      public static var $startFireSound:* = SoundLightningGunStart;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,10,1)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var groundHitEffects:Array = [];
      
      public static var $areaHitEffects:Array = [];
      
      public static var $continuous:Boolean = true;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(17,17);
      
      public static var $mobility:Number = 1;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticleLightning;
      
      public static var $matchCurrencyCost:Number = 1500;
      
      public static var $icon:Class = IconLightningGun;
      
      public static var $group:String = WeaponGroups.BEAM;
      
      public static var $fireType:String = "beam";
      
      public static var $wallDamage:Number = 0;
      
      public static var $killReward:Number = 50;
      
      public static var $cameraImpulse:Number = 2;
      
      public function WD_LG()
      {
         super();
      }
   }
}

