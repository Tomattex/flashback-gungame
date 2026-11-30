// Readable reference copy - original obfuscated name: weapons.§_-bG§
package weapons
{
   import beams.BeamShockRifle;
   import flash.geom.Point;
   
   public class WD_ShockRifle
   {
      
      public static var $type:String = "weapon";
      
      public static var $fullName:String = "Shock Rifle";
      
      public static var $dbName:String = "ShockRifle";
      
      public static var $projectileType:Class = BeamShockRifle;
      
      public static var $fireRateDelay:Number = 600;
      
      public static var $spread:Number = 5 * (Math.PI / 180);
      
      public static var $projectilesPerShot:Number = 1;
      
      public static var $shotsPerMag:Number = Infinity;
      
      public static var $reloadTime:Number = 1300;
      
      public static var $recoilAmount:Number = 0;
      
      public static var $angleVariance:Number = 0 * (Math.PI / 180);
      
      public static var $velocityVariance:Number = 0;
      
      public static var $automatic:Boolean = true;
      
      public static var $fireSound:* = SoundShockRifleFire;
      
      public static var $fireSoundContinuous:Boolean = false;
      
      public static var $reloadSound:Class = SoundWeaponReload;
      
      public static var $championHitEffects:Array = [new ChampionHitEffectDefinition("health",ChampionHitEffectDefinition.RELATION_ABSOLUTE,35,1)];
      
      public static var $ownChampionHitEffects:Array = [];
      
      public static var groundHitEffects:Array = [];
      
      public static var $areaHitEffects:Array = [];
      
      public static var $continuous:Boolean = false;
      
      public static var $fullAimDisplaceAmount:Number = 10;
      
      public static var $bulletSpawnPosition:Point = new Point(17,17);
      
      public static var $mobility:Number = 1;
      
      public static var $muzzleParticleEffects:Class = null;
      
      public static var $matchCurrencyCost:Number = 800;
      
      public static var $icon:Class = IconShockRifle;
      
      public static var $group:String = WeaponGroups.BEAM;
      
      public static var $fireType:String = "beam";
      
      public static var $wallDamage:Number = 7;
      
      public static var $killReward:Number = 125;
      
      public static var $cameraImpulse:Number = 4;
      
      public function WD_ShockRifle()
      {
         super();
      }
   }
}

