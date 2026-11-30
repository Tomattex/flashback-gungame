// Readable reference copy - original obfuscated name: §_-L4§
package
{
   import caurina_transitions.Tweener;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol778")]
   public class PlainTextBubble extends MovieClip
   {
      
      public var plainBubbleText:TextField;
      
      private var bubbleShape:Shape;
      
      public var isEditingText:Boolean = false;
      
      public function PlainTextBubble(param1:String)
      {
         super();
         this.plainBubbleText.text = param1;
         this.drawBubbleShape();
         this.plainBubbleText.selectable = false;
         this.alpha = 0;
         Tweener.addTween(this,{
            "alpha":1,
            "time":0.1,
            "transition":"linear"
         });
      }
      
      private function drawBubbleShape() : *
      {
         var _loc1_:Number = Math.min(this.plainBubbleText.textHeight,this.plainBubbleText.height);
         var _loc2_:Number = Math.min(this.plainBubbleText.textWidth,this.plainBubbleText.width);
         this.bubbleShape = new Shape();
         this.bubbleShape.graphics.beginFill(0);
         this.bubbleShape.graphics.moveTo(0,-(_loc1_ + 30) - 10);
         this.bubbleShape.graphics.lineTo(_loc2_ + 30,-(_loc1_ + 30) - 10);
         this.bubbleShape.graphics.lineTo(_loc2_ + 30,-10);
         this.bubbleShape.graphics.lineTo(0,-10);
         this.bubbleShape.graphics.lineTo(0,-170);
         this.bubbleShape.graphics.endFill();
         addChild(this.bubbleShape);
         this.bubbleShape.alpha = 0.7;
         this.plainBubbleText.x = 30 / 2 - (this.plainBubbleText.width - _loc2_) / 2;
         this.plainBubbleText.y = -((_loc1_ + 30) / 2) - _loc1_ / 2 - 10;
         if(_loc1_ >= 38)
         {
            this.plainBubbleText.y -= 4;
         }
         setChildIndex(this.bubbleShape,0);
         this.mouseEnabled = false;
         this.mouseChildren = false;
      }
      
      public function destroy() : *
      {
      }
   }
}

