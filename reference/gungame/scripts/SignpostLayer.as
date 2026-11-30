// Readable reference copy - original obfuscated name: §_-lF§
package
{
   import flash.display.Sprite;
   import flash.geom.Point;
   
   public class SignpostLayer extends Sprite
   {
      
      private var activeSignpostBubble:SignpostBubble;
      
      public function SignpostLayer()
      {
         super();
      }
      
      public function showSignpost(param1:Point, param2:String, param3:Number) : *
      {
         if(this.activeSignpostBubble)
         {
            throw new Error("Creating a signpost bubble but one already exists!");
         }
         this.activeSignpostBubble = new SignpostBubble(param2,param1);
         this.activeSignpostBubble.x = (param1.x + 0.5) * param3 - 20;
         this.activeSignpostBubble.y = param1.y * param3 - 3;
         addChild(this.activeSignpostBubble);
      }
      
      public function hideSignpost() : *
      {
         if(this.activeSignpostBubble)
         {
            this.activeSignpostBubble.destroy();
            removeChild(this.activeSignpostBubble);
            this.activeSignpostBubble = null;
         }
      }
      
      public function get currentSignpostBubble() : SignpostBubble
      {
         return this.activeSignpostBubble;
      }
      
      public function destroy() : *
      {
         this.hideSignpost();
      }
   }
}

