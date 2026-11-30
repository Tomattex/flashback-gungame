// Readable reference copy - original obfuscated name: §_-iS§
package
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   
   public class WindParticle extends Sprite
   {
      
      public var xVelocity:Number;
      
      public var yVelocity:Number;
      
      public var windParticleGraphic:DisplayObject;
      
      public function WindParticle(param1:DisplayObject)
      {
         super();
         this.windParticleGraphic = param1;
         addChild(this.windParticleGraphic);
      }
   }
}

