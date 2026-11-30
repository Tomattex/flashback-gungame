// Readable reference copy - original obfuscated name: §_-e9§
package
{
   import caurina_transitions.Tweener;
   import events.SignpostEvent;
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.events.Event;
   import flash.events.FocusEvent;
   import flash.events.KeyboardEvent;
   import flash.geom.Point;
   import flash.text.TextField;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol859")]
   public class SignpostBubble extends MovieClip
   {
      
      public var signposttext:TextField;
      
      private var bubbleShape:Shape;
      
      private var lastSignpostText:String;
      
      private var signpostBrickPoint:Point;
      
      public var isEditingText:Boolean = false;
      
      public function SignpostBubble(param1:String, param2:Point)
      {
         super();
         this.signposttext.text = param1;
         this.lastSignpostText = param1;
         this.drawBubbleShape();
         this.signposttext.selectable = false;
         this.alpha = 0;
         Tweener.addTween(this,{
            "alpha":1,
            "time":0.1,
            "transition":"linear"
         });
         var _temp_1:* = this;
         this.scaleY = 0.1;
         _temp_1.scaleX = 0.1;
         Tweener.addTween(this,{
            "scaleX":1,
            "scaleY":1,
            "time":0.15,
            "transition":"easeOutBack"
         });
         this.signpostBrickPoint = param2;
      }
      
      private function drawBubbleShape() : *
      {
         var _loc1_:Number = NaN;
         _loc1_ = Math.min(this.signposttext.textHeight,this.signposttext.height);
         var _loc2_:Number = Math.min(this.signposttext.textWidth,this.signposttext.width);
         this.bubbleShape = new Shape();
         this.bubbleShape.graphics.beginFill(0);
         this.bubbleShape.graphics.moveTo(0,-(_loc1_ + 30) - 10);
         this.bubbleShape.graphics.lineTo(_loc2_ + 30,-(_loc1_ + 30) - 10);
         this.bubbleShape.graphics.lineTo(_loc2_ + 30,-10);
         this.bubbleShape.graphics.lineTo(30,-10);
         this.bubbleShape.graphics.lineTo(20,0);
         this.bubbleShape.graphics.lineTo(10,-10);
         this.bubbleShape.graphics.lineTo(0,-10);
         this.bubbleShape.graphics.lineTo(0,-170);
         this.bubbleShape.graphics.endFill();
         addChild(this.bubbleShape);
         this.bubbleShape.alpha = 0.7;
         this.signposttext.x = 30 / 2 - (this.signposttext.width - _loc2_) / 2;
         this.signposttext.y = -((_loc1_ + 30) / 2) - _loc1_ / 2 - 10;
         if(_loc1_ >= 38)
         {
            this.signposttext.y -= 4;
         }
         setChildIndex(this.bubbleShape,0);
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.mouseEnabled = false;
         this.mouseChildren = false;
      }
      
      private function onAddedToStage(param1:Event) : *
      {
         stage.addEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp);
      }
      
      private function onStageKeyUp(param1:KeyboardEvent) : *
      {
         if(GameSession.world.levelEditor)
         {
            if(param1.shiftKey && param1.keyCode == 13)
            {
               this.endSignpostEdit();
            }
            else if(param1.keyCode == 84)
            {
               if(!stage.focus || stage.focus.name != "inputtext" && stage.focus.name != "signposttext")
               {
                  this.beginSignpostEdit();
               }
            }
         }
      }
      
      public function beginSignpostEdit() : *
      {
         this.signposttext.selectable = true;
         stage.focus = this.signposttext;
         this.signposttext.addEventListener(Event.ENTER_FRAME,this.onSignpostTextFrame,false,0,true);
         this.signposttext.setSelection(this.signposttext.length,this.signposttext.length);
         this.isEditingText = true;
      }
      
      public function endSignpostEdit(param1:Event = null) : *
      {
         this.signposttext.removeEventListener(FocusEvent.FOCUS_OUT,this.endSignpostEdit);
         this.signposttext.selectable = false;
         if(!stage.focus || stage.focus.name != "inputtext")
         {
            stage.focus = GunGameMain.focusTool;
         }
         this.signposttext.removeEventListener(Event.ENTER_FRAME,this.onSignpostTextFrame);
         dispatchEvent(new SignpostEvent(SignpostEvent.END_EDIT,this.signpostBrickPoint,this.signposttext.text));
         this.isEditingText = false;
      }
      
      private function onSignpostTextFrame(param1:Event) : *
      {
         if(this.signposttext.text != this.lastSignpostText)
         {
            this.redrawBubbleShape();
         }
         this.lastSignpostText = this.signposttext.text;
      }
      
      private function redrawBubbleShape() : *
      {
         removeChild(this.bubbleShape);
         this.drawBubbleShape();
      }
      
      public function destroy() : *
      {
         stage.removeEventListener(KeyboardEvent.KEY_UP,this.onStageKeyUp);
         this.signposttext.removeEventListener(Event.ENTER_FRAME,this.onSignpostTextFrame);
         this.signposttext.removeEventListener(FocusEvent.FOCUS_OUT,this.endSignpostEdit);
      }
   }
}

