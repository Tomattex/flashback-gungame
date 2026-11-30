// Readable reference copy - original obfuscated name: weapons.§_-Ev§
package weapons
{
   import flash.geom.Point;
   import particles.MuzzleParticleStandard;
   import projectiles.ProjectileCrossbowBolt;
   
   public class WD_Crossbow
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "Crossbow";
      
      public static var $dbName:String = "Crossbow";
      
      public static var $projectileType:Class = ProjectileCrossbowBolt;
      
      public static var $fireRateDelay:Number = 500;
      
      public static var $spread:Number = 5 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 1;
      
      public static var $shotsPerMag:Number = 1;
      
      public static var $reloadTime:Number = 1200;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 1 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 0;
      
      public static var $automatic:Boolean = false;
      
      public static var $fireSound:* = SoundCrossbowFire;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundCrossbowReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,60,1)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var groundHitEffects:Array = [];
      
      public static var $areaHitEffects:Array = [];
      
      public static var $continuous:Boolean = false;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(17,17);
      
      public static var $mobility:Number = 1.2;
      
      public static var $muzzleParticleEffects:Class = MuzzleParticleStandard;
      
      public static var $matchCurrencyCost:Number = 500;
      
      public static var $icon:Class = IconCrossbow;
      
      public static var $group:String = WeaponGroups.SPECIAL;
      
      public static var $fireType:String = "projectile";
      
      public static var $wallDamage:Number = 10;
      
      public static var $killReward:Number = 300;
      
      public static var $cameraImpulse:Number = 4;
      
      public function WD_Crossbow()
      {
         super();
      }
   }
}

