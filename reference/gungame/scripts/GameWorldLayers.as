// Readable reference copy - original obfuscated name: §_-Fw§
package
{
   import levels.SpawnHighlight;
   import levels.LevelData;
   import gskinner_geom.ColorMatrix;
   import flash.display.Sprite;
   import flash.filters.ColorMatrixFilter;
   import ui.DamageFlashOverlay;
   
   public class GameWorldLayers extends Sprite
   {
      
      public var tileLayer:Sprite;
      
      public var champions:Sprite;
      
      public var championsBehind:Sprite;
      
      public var beams:Sprite;
      
      public var particles:Sprite;
      
      public var projectiles:Sprite;
      
      public var background:Background;
      
      public var signpostLayer:SignpostLayer;
      
      public var gibs:Sprite;
      
      public var explosionLayer:Sprite;
      
      public var windParticles:WindParticleLayer;
      
      public var damageFlash:DamageFlashOverlay;
      
      public var spawnHighlight:SpawnHighlight;
      
      private var lightingColorMatrix:ColorMatrix = new ColorMatrix();
      
      public function GameWorldLayers(param1:LevelData)
      {
         super();
         if(param1.blockBaseBrightness == 0.5)
         {
            this.background = new Background(new BitmapBackgroundNight());
         }
         else
         {
            this.background = new Background(new BitmapBackgroundDay());
         }
         this.windParticles = new WindParticleLayer();
         this.tileLayer = new Sprite();
         this.spawnHighlight = new SpawnHighlight();
         this.champions = new Sprite();
         this.champions.name = "champions";
         this.championsBehind = new Sprite();
         this.championsBehind.name = "championsBehind";
         this.beams = new Sprite();
         this.particles = new Sprite();
         this.projectiles = new Sprite();
         this.signpostLayer = new SignpostLayer();
         this.gibs = new Sprite();
         this.explosionLayer = new Sprite();
         this.damageFlash = new DamageFlashOverlay();
         this.damageFlash.mouseEnabled = false;
         addChild(this.background);
         addChild(this.windParticles);
         addChild(this.championsBehind);
         addChild(this.tileLayer);
         addChild(this.spawnHighlight);
         addChild(this.champions);
         addChild(this.beams);
         addChild(this.particles);
         addChild(this.projectiles);
         addChild(this.gibs);
         addChild(this.explosionLayer);
         addChild(this.signpostLayer);
         addChild(this.damageFlash);
         this.windParticles.initialize(WindParticleLayer.IN_GAME_WIND_PARTICLE_COUNT);
         this.setBackgroundBrightness(param1.backgroundBrightness);
      }
      
      public function set panX(param1:Number) : *
      {
         this.champions.x = param1;
         this.championsBehind.x = param1;
         this.spawnHighlight.x = param1;
         this.beams.x = param1;
         this.particles.x = param1;
         this.projectiles.x = param1;
         this.gibs.x = param1;
         this.signpostLayer.x = param1;
         this.explosionLayer.x = param1;
      }
      
      public function set panY(param1:Number) : *
      {
         this.champions.y = param1;
         this.championsBehind.y = param1;
         this.spawnHighlight.y = param1;
         this.beams.y = param1;
         this.particles.y = param1;
         this.projectiles.y = param1;
         this.gibs.y = param1;
         this.signpostLayer.y = param1;
         this.explosionLayer.y = param1;
      }
      
      public function destroy() : *
      {
         this.signpostLayer.destroy();
         removeChild(this.background);
         removeChild(this.windParticles);
         removeChild(this.championsBehind);
         removeChild(this.tileLayer);
         removeChild(this.spawnHighlight);
         removeChild(this.champions);
         removeChild(this.beams);
         removeChild(this.particles);
         removeChild(this.projectiles);
         removeChild(this.gibs);
         removeChild(this.signpostLayer);
         removeChild(this.explosionLayer);
         this.windParticles.destroy();
         this.windParticles = null;
         this.background = null;
         this.championsBehind = null;
         this.tileLayer = null;
         this.spawnHighlight = null;
         this.champions = null;
         this.beams = null;
         this.particles = null;
         this.projectiles = null;
         this.gibs = null;
         this.signpostLayer = null;
         this.explosionLayer = null;
      }
      
      public function setBackgroundHue(param1:Number) : *
      {
         this.lightingColorMatrix.adjustHue(param1);
         this.background.filters = [new ColorMatrixFilter(this.lightingColorMatrix)];
      }
      
      public function setBackgroundSaturation(param1:Number) : *
      {
         this.lightingColorMatrix.adjustSaturation(param1);
         this.background.filters = [new ColorMatrixFilter(this.lightingColorMatrix)];
      }
      
      public function setBackgroundBrightness(param1:Number) : *
      {
         this.lightingColorMatrix.adjustBrightness(param1);
         this.background.filters = [new ColorMatrixFilter(this.lightingColorMatrix)];
      }
   }
}

