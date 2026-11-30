// Readable reference copy - original obfuscated name: §_-d8§
package
{
   import gskinner_geom.ColorMatrix;
   import flash.display.Bitmap;
   import flash.display.Sprite;
   import flash.filters.ColorMatrixFilter;
   import flash.geom.ColorTransform;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.getDefinitionByName;
   
   public class ChampionGraphic extends Sprite
   {
      
      public static var walkFrameTicks:Number = 3;
      
      public static var LIGHTING_BRIGHTNESS_FACTOR:Number = 1.11;
      
      private var walkFrameIndex:Number = 0;
      
      private var legsBitmap:Bitmap;
      
      private var torsoBitmap:Bitmap;
      
      private var otherPartBitmap:Bitmap;
      
      private var jetpackBitmap:Bitmap;
      
      private var headBitmap:Bitmap;
      
      private var hairBitmap:Bitmap;
      
      private var legsFrames:Array = new Array(7);
      
      private var torsoFrames:Array = new Array(7);
      
      private var otherPartFrames:Array = new Array(7);
      
      private var jetpackFrames:Array = new Array(7);
      
      private var headFrames:Array = new Array(7);
      
      private var hairFrames:Array = new Array(7);
      
      private var lastWalkFrameTick:Number = 0;
      
      private var appearanceData:ChampionGraphicData;
      
      private var lightingLevel:Number;
      
      private var isFacingRight:Boolean = true;
      
      public function ChampionGraphic(param1:ChampionGraphicData, param2:Number = 0.5)
      {
         super();
         this.appearanceData = param1;
         this.lightingLevel = param2;
         this.buildLayerFrames();
      }
      
      private function buildLayerFrames() : *
      {
         var _loc1_:Class = null;
         var _loc2_:ColorMatrix = new ColorMatrix();
         var _loc3_:Number = (this.lightingLevel + 0.4) * LIGHTING_BRIGHTNESS_FACTOR;
         var _loc4_:* = 0;
         while(_loc4_ < 7)
         {
            _loc1_ = getDefinitionByName(String("legs_" + this.appearanceData.legsID + "_" + _loc4_)) as Class;
            this.legsFrames[_loc4_] = new _loc1_();
            _loc2_.adjustColor(this.appearanceData.legsHSL[2],0,this.appearanceData.legsHSL[1],this.appearanceData.legsHSL[0]);
            this.legsFrames[_loc4_].applyFilter(this.legsFrames[_loc4_],this.legsFrames[_loc4_].rect,new Point(),new ColorMatrixFilter(_loc2_));
            _loc2_.reset();
            this.legsFrames[_loc4_].colorTransform(new Rectangle(0,0,this.legsFrames[_loc4_].width,this.legsFrames[_loc4_].height),new ColorTransform(_loc3_,_loc3_,_loc3_,1));
            _loc1_ = getDefinitionByName(String("torso_" + this.appearanceData.torsoID + "_" + _loc4_)) as Class;
            this.torsoFrames[_loc4_] = new _loc1_();
            _loc2_.adjustColor(this.appearanceData.torsoHSL[2],0,this.appearanceData.torsoHSL[1],this.appearanceData.torsoHSL[0]);
            this.torsoFrames[_loc4_].applyFilter(this.torsoFrames[_loc4_],this.torsoFrames[_loc4_].rect,new Point(),new ColorMatrixFilter(_loc2_));
            _loc2_.reset();
            this.torsoFrames[_loc4_].colorTransform(new Rectangle(0,0,this.torsoFrames[_loc4_].width,this.torsoFrames[_loc4_].height),new ColorTransform(_loc3_,_loc3_,_loc3_,1));
            _loc1_ = getDefinitionByName(String("other_" + this.appearanceData.otherID + "_" + _loc4_)) as Class;
            this.otherPartFrames[_loc4_] = new _loc1_();
            this.otherPartFrames[_loc4_].colorTransform(new Rectangle(0,0,this.otherPartFrames[_loc4_].width,this.otherPartFrames[_loc4_].height),new ColorTransform(_loc3_,_loc3_,_loc3_,1));
            _loc1_ = getDefinitionByName(String("jetpack_" + this.appearanceData.jetpackID + "_" + _loc4_)) as Class;
            this.jetpackFrames[_loc4_] = new _loc1_();
            this.jetpackFrames[_loc4_].colorTransform(new Rectangle(0,0,this.jetpackFrames[_loc4_].width,this.jetpackFrames[_loc4_].height),new ColorTransform(_loc3_,_loc3_,_loc3_,1));
            _loc1_ = getDefinitionByName(String("head_" + this.appearanceData.headID + "_" + _loc4_)) as Class;
            this.headFrames[_loc4_] = new _loc1_();
            this.headFrames[_loc4_].colorTransform(new Rectangle(0,0,this.headFrames[_loc4_].width,this.headFrames[_loc4_].height),new ColorTransform(_loc3_,_loc3_,_loc3_,1));
            _loc1_ = getDefinitionByName(String("hair_" + this.appearanceData.headID + "_" + _loc4_)) as Class;
            this.hairFrames[_loc4_] = new _loc1_();
            _loc2_.adjustColor(this.appearanceData.headHSL[2],0,this.appearanceData.headHSL[1],this.appearanceData.headHSL[0]);
            this.hairFrames[_loc4_].applyFilter(this.hairFrames[_loc4_],this.hairFrames[_loc4_].rect,new Point(),new ColorMatrixFilter(_loc2_));
            _loc2_.reset();
            this.hairFrames[_loc4_].colorTransform(new Rectangle(0,0,this.hairFrames[_loc4_].width,this.hairFrames[_loc4_].height),new ColorTransform(_loc3_,_loc3_,_loc3_,1));
            _loc4_++;
         }
         this.legsBitmap = new Bitmap(this.legsFrames[0]);
         this.torsoBitmap = new Bitmap(this.torsoFrames[0]);
         this.otherPartBitmap = new Bitmap(this.otherPartFrames[0]);
         this.jetpackBitmap = new Bitmap(this.jetpackFrames[0]);
         this.headBitmap = new Bitmap(this.headFrames[0]);
         this.hairBitmap = new Bitmap(this.hairFrames[0]);
         addChild(this.legsBitmap);
         addChild(this.torsoBitmap);
         addChild(this.otherPartBitmap);
         addChild(this.jetpackBitmap);
         addChild(this.headBitmap);
         addChild(this.hairBitmap);
         this.legsBitmap.smoothing = false;
         this.torsoBitmap.smoothing = false;
         this.otherPartBitmap.smoothing = false;
         this.jetpackBitmap.smoothing = false;
         this.headBitmap.smoothing = false;
         this.hairBitmap.smoothing = false;
      }
      
      public function clear() : *
      {
         if(this.legsBitmap)
         {
            removeChild(this.legsBitmap);
            this.legsBitmap = null;
         }
         if(this.torsoBitmap)
         {
            removeChild(this.torsoBitmap);
            this.torsoBitmap = null;
         }
         if(this.otherPartBitmap)
         {
            removeChild(this.otherPartBitmap);
            this.otherPartBitmap = null;
         }
         if(this.jetpackBitmap)
         {
            removeChild(this.jetpackBitmap);
            this.jetpackBitmap = null;
         }
         if(this.headBitmap)
         {
            removeChild(this.headBitmap);
            this.headBitmap = null;
         }
         if(this.hairBitmap)
         {
            removeChild(this.hairBitmap);
            this.hairBitmap = null;
         }
      }
      
      public function stepWalkForward() : *
      {
         if(PhysicsTicker.frameCount >= this.lastWalkFrameTick + walkFrameTicks)
         {
            if(++this.walkFrameIndex == 7)
            {
               this.walkFrameIndex = 1;
            }
            this.draw();
            this.lastWalkFrameTick = PhysicsTicker.frameCount;
         }
      }
      
      public function stepWalkBackward() : *
      {
         if(PhysicsTicker.frameCount >= this.lastWalkFrameTick + walkFrameTicks)
         {
            if(--this.walkFrameIndex <= 0)
            {
               this.walkFrameIndex = 6;
            }
            this.draw();
            this.lastWalkFrameTick = PhysicsTicker.frameCount;
         }
      }
      
      public function stand() : *
      {
         if(this.walkFrameIndex != 0)
         {
            this.walkFrameIndex = 0;
            this.draw();
            this.lastWalkFrameTick = 0;
         }
      }
      
      public function headOnly() : *
      {
         this.legsBitmap.visible = false;
         this.torsoBitmap.visible = false;
         this.otherPartBitmap.visible = false;
         this.jetpackBitmap.visible = false;
      }
      
      public function draw() : *
      {
         this.legsBitmap.bitmapData = this.legsFrames[this.walkFrameIndex];
         this.torsoBitmap.bitmapData = this.torsoFrames[this.walkFrameIndex];
         this.otherPartBitmap.bitmapData = this.otherPartFrames[this.walkFrameIndex];
         this.jetpackBitmap.bitmapData = this.jetpackFrames[this.walkFrameIndex];
         this.headBitmap.bitmapData = this.headFrames[this.walkFrameIndex];
         this.hairBitmap.bitmapData = this.hairFrames[this.walkFrameIndex];
      }
      
      public function changeLighting(param1:Number) : *
      {
         this.clear();
         this.lightingLevel = param1;
         this.buildLayerFrames();
      }
      
      public function faceLeft(param1:Number) : *
      {
         if(this.isFacingRight)
         {
            this.isFacingRight = false;
            this.legsBitmap.scaleX = -1;
            this.torsoBitmap.scaleX = -1;
            this.otherPartBitmap.scaleX = -1;
            this.jetpackBitmap.scaleX = -1;
            this.headBitmap.scaleX = -1;
            this.hairBitmap.scaleX = -1;
            this.legsBitmap.x = this.torsoBitmap.x = this.otherPartBitmap.x = this.jetpackBitmap.x = this.headBitmap.x = this.hairBitmap.x = param1;
         }
      }
      
      public function faceRight(param1:Number) : *
      {
         if(!this.isFacingRight)
         {
            this.isFacingRight = true;
            this.legsBitmap.scaleX = 1;
            this.torsoBitmap.scaleX = 1;
            this.otherPartBitmap.scaleX = 1;
            this.jetpackBitmap.scaleX = 1;
            this.headBitmap.scaleX = 1;
            this.hairBitmap.scaleX = 1;
            this.legsBitmap.x = this.torsoBitmap.x = this.otherPartBitmap.x = this.jetpackBitmap.x = this.headBitmap.x = this.hairBitmap.x = 0;
         }
      }
      
      public function destroy() : *
      {
         this.walkFrameIndex = null;
         this.legsBitmap = null;
         this.torsoBitmap = null;
         this.otherPartBitmap = null;
         this.jetpackBitmap = null;
         this.headBitmap = null;
         this.hairBitmap = null;
         this.legsFrames = null;
         this.torsoFrames = null;
         this.otherPartFrames = null;
         this.jetpackFrames = null;
         this.headFrames = null;
         this.hairFrames = null;
         this.lastWalkFrameTick = null;
         this.appearanceData = null;
      }
   }
}

