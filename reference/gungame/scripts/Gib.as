// Readable reference copy - original obfuscated name: §_-AH§
package
{
   import levels.LevelData;
   import gskinner_geom.ColorMatrix;
   import events.*;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.filters.ColorMatrixFilter;
   import flash.geom.ColorTransform;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.*;
   import particles.*;
   
   public class Gib extends Sprite
   {
      
      public static var $stayTime:Number = 5000;
      
      public static var drag:Number = 0.02;
      
      public static var gravityScale:Number = 0.5;
      
      private var _maxSearchDistance:Number = 20;
      
      private var _bitmap1:Bitmap;
      
      private var _bitmap2:Bitmap;
      
      private var gibUnusedA:Number;
      
      private var gibUnusedB:Number;
      
      private var _xVelocity:Number;
      
      private var _yVelocity:Number;
      
      private var _id:Number;
      
      private var _vector:Point;
      
      private var gibExpiryTimeout:*;
      
      private var _gravity:Number;
      
      public function Gib(param1:Number, param2:String, param3:Number, param4:Point, param5:Point, param6:LevelData)
      {
         var _loc7_:Class = null;
         var _loc8_:Class = null;
         var _loc9_:BitmapData = null;
         var _loc10_:BitmapData = null;
         super();
         var _loc11_:ChampionGraphicData = GameSession.players[param3].playerStats.currentSetup;
         var _loc12_:ColorMatrix = new ColorMatrix();
         var _loc13_:Number = (param6.blockBaseBrightness + 0.4) * ChampionGraphic.LIGHTING_BRIGHTNESS_FACTOR;
         if(param2 == "head")
         {
            _loc7_ = getDefinitionByName(String("head_" + _loc11_.headID + "_" + 0)) as Class;
            _loc8_ = getDefinitionByName(String("hair_" + _loc11_.headID + "_" + 0)) as Class;
            _loc9_ = new _loc7_();
            _loc10_ = new _loc8_();
            _loc12_.adjustColor(_loc11_.headHSL[2],0,_loc11_.headHSL[1],_loc11_.headHSL[0]);
            _loc10_.applyFilter(_loc10_,_loc10_.rect,new Point(),new ColorMatrixFilter(_loc12_));
            _loc12_.reset();
            _loc9_.colorTransform(new Rectangle(0,0,_loc9_.width,_loc9_.height),new ColorTransform(_loc13_,_loc13_,_loc13_,1));
            _loc10_.colorTransform(new Rectangle(0,0,_loc9_.width,_loc9_.height),new ColorTransform(_loc13_,_loc13_,_loc13_,1));
         }
         else if(param2 == "torso")
         {
            _loc7_ = getDefinitionByName(String("torso_" + _loc11_.torsoID + "_" + 0)) as Class;
            _loc8_ = getDefinitionByName(String("other_" + _loc11_.torsoID + "_" + 0)) as Class;
            _loc9_ = new _loc7_();
            _loc10_ = new _loc8_();
            _loc12_.adjustColor(_loc11_.torsoHSL[2],0,_loc11_.torsoHSL[1],_loc11_.torsoHSL[0]);
            _loc9_.applyFilter(_loc9_,_loc9_.rect,new Point(),new ColorMatrixFilter(_loc12_));
            _loc12_.reset();
            _loc9_.colorTransform(new Rectangle(0,0,_loc9_.width,_loc9_.height),new ColorTransform(_loc13_,_loc13_,_loc13_,1));
            _loc10_.colorTransform(new Rectangle(0,0,_loc9_.width,_loc9_.height),new ColorTransform(_loc13_,_loc13_,_loc13_,1));
         }
         else if(param2 == "jetpack")
         {
            _loc7_ = getDefinitionByName(String("jetpack_" + _loc11_.jetpackID + "_" + 0)) as Class;
            _loc9_ = new _loc7_();
            _loc9_.colorTransform(new Rectangle(0,0,_loc9_.width,_loc9_.height),new ColorTransform(_loc13_,_loc13_,_loc13_,1));
         }
         else if(param2 == "legs")
         {
            _loc7_ = getDefinitionByName(String("legs_" + _loc11_.legsID + "_" + 0)) as Class;
            _loc9_ = new _loc7_();
            _loc12_.adjustColor(_loc11_.legsHSL[2],0,_loc11_.legsHSL[1],_loc11_.legsHSL[0]);
            _loc9_.applyFilter(_loc9_,_loc9_.rect,new Point(),new ColorMatrixFilter(_loc12_));
            _loc12_.reset();
            _loc9_.colorTransform(new Rectangle(0,0,_loc9_.width,_loc9_.height),new ColorTransform(_loc13_,_loc13_,_loc13_,1));
         }
         this._gravity = param6.gravity;
         this._bitmap1 = new Bitmap(_loc9_);
         addChild(this._bitmap1);
         if(_loc10_)
         {
            this._bitmap2 = new Bitmap(_loc10_);
            addChild(this._bitmap2);
         }
         if(param2 == "head")
         {
            this._bitmap1.x = -5;
            this._bitmap1.y = -5;
            this._bitmap2.x = -5;
            this._bitmap2.y = -5;
         }
         else if(param2 == "torso")
         {
            this._bitmap1.x = -5;
            this._bitmap1.y = -10;
            this._bitmap2.x = -5;
            this._bitmap2.y = -10;
         }
         else if(param2 == "jetpack")
         {
            this._bitmap1.x = -3;
            this._bitmap1.y = -10;
         }
         else if(param2 == "legs")
         {
            this._bitmap1.x = -5;
            this._bitmap1.y = -20;
         }
         this._id = param1;
         this._xVelocity = param5.x * (Math.random() * 0.2 + 0.9);
         this._yVelocity = param5.y * (Math.random() * 0.2 + 0.9);
         this._vector = param5;
         this.x = param4.x;
         this.y = param4.y;
         this.addEventListener(Event.ENTER_FRAME,this.stepFrame);
         addEventListener(Event.ADDED_TO_STAGE,this.handleAddedToStage);
         this.gibExpiryTimeout = setTimeout(this.dispatchGibExpired,$stayTime);
      }
      
      private function dispatchGibExpired() : *
      {
         this.dispatchEvent(new Event("expired"));
      }
      
      private function handleAddedToStage(param1:Event) : *
      {
         removeEventListener(Event.ADDED_TO_STAGE,this.handleAddedToStage);
         if(Settings.goreEnabled)
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.START_PARTICLE,2,ParticleGibBlood,new Point(this.x,this.y),"gib" + String(this._id),this._vector));
         }
      }
      
      private function stepFrame(param1:Event) : *
      {
         this._xVelocity *= 1 - drag;
         this._yVelocity *= 1 - drag;
         this._yVelocity += gravityScale * this._gravity;
         this.x += this._xVelocity;
         this.y += this._yVelocity;
         this.rotation += 4;
         if(Settings.goreEnabled)
         {
            dispatchEvent(new ParticleEvent(ParticleEvent.MOVE_PARTICLE,2,null,new Point(this.x,this.y),"gib" + String(this._id),new Point(this._xVelocity,this._yVelocity)));
         }
      }
      
      public function destroy() : *
      {
         dispatchEvent(new ParticleEvent(ParticleEvent.DELETE_PARTICLE,2,null,null,"gib" + String(this._id)));
         this._bitmap1 = null;
         this._bitmap2 = null;
         this._vector = null;
         clearTimeout(this.gibExpiryTimeout);
         this.gibExpiryTimeout = null;
         removeEventListener(Event.ENTER_FRAME,this.stepFrame);
         removeEventListener(Event.ADDED_TO_STAGE,this.handleAddedToStage);
      }
      
      public function get id() : Number
      {
         return this._id;
      }
   }
}

