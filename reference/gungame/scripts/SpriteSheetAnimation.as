// Readable reference copy - original obfuscated name: §_-bJ§
package
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   
   public class SpriteSheetAnimation extends Sprite
   {
      
      public static const STATE_IDLE:String = "idle";
      
      public static const STATE_RUNNING:String = "running";
      
      public static const STATE_CROUCHING_IDLE:String = "crouchingIdle";
      
      public static const STATE_CROUCHING:String = "crouching";
      
      public static const STATE_MID_AIR:String = "midAir";
      
      public static const DIRECTION_FORWARDS:String = "forwards";
      
      public static const DIRECTION_BACKWARDS:String = "backwards";
      
      private var spriteSheetData:BitmapData;
      
      private var frameBitmap:Bitmap;
      
      private var frameWidth:Number;
      
      private var frameHeight:Number;
      
      private var sheetColumns:Number;
      
      private var frameIndex:Number;
      
      private var activeState:String;
      
      public var direction:String = "forwards";
      
      private var animationUnused:Number = 0;
      
      private var ticksPerFrame:Number = 85;
      
      private var _idleStart:Number = 0;
      
      private var idleEndFrame:Number = 0;
      
      private var _runStart:Number = 10;
      
      private var runEndFrame:Number = 19;
      
      private var _crouchIdleStart:Number = 20;
      
      private var crouchIdleEndFrame:Number = 24;
      
      private var _crouchStart:Number = 20;
      
      private var crouchEndFrame:Number = 24;
      
      private var _midAirStart:Number = 25;
      
      private var midAirEndFrame:Number = 25;
      
      private var displayDurationFrames:Number = 28;
      
      public function SpriteSheetAnimation(param1:BitmapData, param2:Number, param3:Number, param4:Number, param5:Number, param6:Number, param7:Number, param8:Number, param9:Number, param10:String = "idle")
      {
         super();
         this.spriteSheetData = param1;
         this.ticksPerFrame = param2;
         this._idleStart = 0;
         this.idleEndFrame = param3 - 1;
         this._runStart = param3;
         this.runEndFrame = param4 - 1;
         this._crouchIdleStart = param4;
         this.crouchIdleEndFrame = param5 - 1;
         this._crouchStart = param5;
         this.crouchEndFrame = param6 - 1;
         this._midAirStart = param6;
         this.midAirEndFrame = param7 - 1;
         this.sheetColumns = param1.width;
         this.frameIndex = 0;
         addEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
         this.frameWidth = param8;
         this.frameHeight = param9;
         this.activeState = param10;
         this.frameBitmap = new Bitmap(new BitmapData(this.frameWidth,this.frameHeight));
         addChild(this.frameBitmap);
      }
      
      public function faceLeft() : *
      {
         this.frameBitmap.scaleX = -1;
         this.frameBitmap.x = this.frameBitmap.width;
      }
      
      public function faceRight() : *
      {
         this.frameBitmap.scaleX = 1;
         this.frameBitmap.x = 0;
      }
      
      private function handleEnterFrame(param1:Event) : *
      {
         if(PhysicsTicker.frameCount % this.ticksPerFrame == 0)
         {
            if(this.direction == DIRECTION_FORWARDS)
            {
               ++this.frameIndex;
            }
            else
            {
               --this.frameIndex;
            }
         }
         switch(this.activeState)
         {
            case STATE_IDLE:
               if(this.frameIndex > this.idleEndFrame)
               {
                  this.frameIndex = this._idleStart;
                  break;
               }
               if(this.frameIndex < this._idleStart)
               {
                  this.frameIndex = this.idleEndFrame;
               }
               break;
            case STATE_RUNNING:
               if(this.frameIndex > this.runEndFrame)
               {
                  this.frameIndex = this._runStart;
                  break;
               }
               if(this.frameIndex < this._runStart)
               {
                  this.frameIndex = this.runEndFrame;
               }
               break;
            case STATE_CROUCHING_IDLE:
               if(this.frameIndex > this.crouchIdleEndFrame)
               {
                  this.frameIndex = this._crouchIdleStart;
                  break;
               }
               if(this.frameIndex < this._crouchIdleStart)
               {
                  this.frameIndex = this.crouchIdleEndFrame;
               }
               break;
            case STATE_CROUCHING:
               if(this.frameIndex > this.crouchEndFrame)
               {
                  this.frameIndex = this._crouchStart;
                  break;
               }
               if(this.frameIndex < this._crouchStart)
               {
                  this.frameIndex = this.crouchEndFrame;
               }
               break;
            case STATE_MID_AIR:
               if(this.frameIndex > this.midAirEndFrame)
               {
                  this.frameIndex = this._midAirStart;
                  break;
               }
               if(this.frameIndex < this._midAirStart)
               {
                  this.frameIndex = this.midAirEndFrame;
               }
         }
         this.drawSheetFrame(this.frameIndex);
      }
      
      public function set state(param1:String) : *
      {
         this.activeState = param1;
         switch(this.activeState)
         {
            case STATE_IDLE:
               if(!(this.frameIndex >= this._idleStart && this.frameIndex <= this.idleEndFrame))
               {
                  this.frameIndex = this._idleStart;
               }
               break;
            case STATE_RUNNING:
               if(!(this.frameIndex >= this._runStart && this.frameIndex <= this.runEndFrame))
               {
                  this.frameIndex = this._runStart;
               }
               break;
            case STATE_CROUCHING_IDLE:
               if(!(this.frameIndex >= this._crouchIdleStart && this.frameIndex <= this.crouchIdleEndFrame))
               {
                  this.frameIndex = this._crouchIdleStart;
               }
               break;
            case STATE_CROUCHING:
               if(!(this.frameIndex >= this._crouchStart && this.frameIndex <= this.crouchEndFrame))
               {
                  this.frameIndex = this._crouchStart;
               }
               break;
            case STATE_MID_AIR:
               if(!(this.frameIndex >= this._midAirStart && this.frameIndex <= this.midAirEndFrame))
               {
                  this.frameIndex = this._midAirStart;
               }
         }
      }
      
      private function drawSheetFrame(param1:int) : void
      {
         this.frameBitmap.bitmapData.copyPixels(this.spriteSheetData,new Rectangle(param1 % this.sheetColumns * this.frameWidth,Math.floor(param1 / this.sheetColumns) * this.frameHeight,this.frameWidth,this.frameHeight),new Point(0,0));
      }
      
      public function destroy() : *
      {
         removeEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
      }
   }
}

