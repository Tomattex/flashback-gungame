// Readable reference copy - original obfuscated name: §_-93§
package
{
   import flash.display.Sprite;
   import flash.events.Event;
   
   public class OffscreenPlayerIndicators extends Sprite
   {
      
      private var _championArray:Array;
      
      private var _camera:Camera;
      
      private var indicatorClips:Array;
      
      private var _lastPositionUpdate:Number = 0;
      
      private var gameWorld:GameWorld;
      
      public function OffscreenPlayerIndicators(param1:Array, param2:Camera, param3:GameWorld)
      {
         super();
         this._championArray = param1;
         this.indicatorClips = new Array();
         this._camera = param2;
         this.gameWorld = param3;
         addEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
      }
      
      private function handleEnterFrame(param1:Event) : *
      {
         var _loc2_:* = undefined;
         var _loc3_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc6_:Number = NaN;
         if(GunGameMain.isHeadlessMode)
         {
            return;
         }
         _loc2_ = 0;
         while(_loc2_ < this._championArray.length)
         {
            if(Boolean(this._championArray[_loc2_]) && Boolean(!this.indicatorClips[_loc2_]) && _loc2_ != GameSession.localPlayerIndex)
            {
               this.indicatorClips[_loc2_] = new OffscreenPlayerIndicator();
               addChild(this.indicatorClips[_loc2_]);
               this.indicatorClips[_loc2_].mouseChildren = false;
            }
            else if(!this._championArray[_loc2_] && Boolean(this.indicatorClips[_loc2_]))
            {
               removeChild(this.indicatorClips[_loc2_]);
               this.indicatorClips[_loc2_] = null;
            }
            _loc2_++;
         }
         var _loc9_:Number = (StageSize.stageWidth + 100) / 2;
         var _loc10_:Number = (StageSize.playAreaHeight + 100) / 2;
         var _loc11_:String = "";
         _loc2_ = 0;
         while(_loc2_ < this.indicatorClips.length)
         {
            if(this.indicatorClips[_loc2_])
            {
               if(this._championArray[_loc2_].team == 1)
               {
                  _loc11_ = "<font color=\'#64C5FF\'>";
               }
               else if(this._championArray[_loc2_].team == 2)
               {
                  _loc11_ = "<font color=\'#FFB3B5\'>";
               }
               else
               {
                  _loc11_ = "";
               }
               _loc4_ = this._championArray[_loc2_].x - (this._camera.cameraViewPosition.x + StageSize.stageWidth / 2);
               _loc5_ = this._championArray[_loc2_].y - (this._camera.cameraViewPosition.y + StageSize.playAreaHeight / 2);
               _loc3_ = ChazTools.hypotenuse(_loc4_,_loc5_);
               if(Math.abs(_loc4_) < _loc9_ && Math.abs(_loc5_) < _loc10_)
               {
                  this.indicatorClips[_loc2_].visible = false;
               }
               else
               {
                  this.indicatorClips[_loc2_].visible = true;
                  _loc6_ = Math.atan2(_loc5_,_loc4_);
                  this.indicatorClips[_loc2_].arrow.rotation = _loc6_ * (180 / Math.PI);
                  this.indicatorClips[_loc2_].arrow.x = Math.sin(-_loc6_ + Math.PI / 2) * this.indicatorClips[_loc2_].distancetext.textWidth + 8;
                  this.indicatorClips[_loc2_].arrow.y = Math.cos(-_loc6_ + Math.PI / 2) * 80 / 4;
                  this.indicatorClips[_loc2_].distancetext.htmlText = _loc11_ + this._championArray[_loc2_].rankText + GameSession.players[_loc2_].userName + " (" + String(Math.round(_loc3_ / 32)) + ")";
                  this.indicatorClips[_loc2_].x = StageSize.stageWidth / 2 + Math.sin(-_loc6_ + Math.PI / 2) * 200 * 1.6;
                  this.indicatorClips[_loc2_].y = StageSize.playAreaHeight / 2 + Math.cos(-_loc6_ + Math.PI / 2) * 200;
                  this.indicatorClips[_loc2_].blueflag.visible = false;
                  this.indicatorClips[_loc2_].redflag.visible = false;
                  if(this._championArray[_loc2_].carryingFlag == 1)
                  {
                     this.indicatorClips[_loc2_].blueflag.visible = true;
                     this.indicatorClips[_loc2_].blueflag.x = 0 - this.indicatorClips[_loc2_].distancetext.textWidth / 2 - 10;
                  }
                  else if(this._championArray[_loc2_].carryingFlag == 2)
                  {
                     this.indicatorClips[_loc2_].redflag.visible = true;
                     this.indicatorClips[_loc2_].redflag.x = 0 - this.indicatorClips[_loc2_].distancetext.textWidth / 2 - 10;
                  }
               }
            }
            _loc2_++;
         }
      }
      
      public function destroy() : *
      {
         removeEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
         this._championArray = null;
         this._camera = null;
         this.gameWorld = null;
         var _loc1_:* = 0;
         while(_loc1_ < this.indicatorClips.length)
         {
            if(this.indicatorClips[_loc1_])
            {
               removeChild(this.indicatorClips[_loc1_]);
               this.indicatorClips[_loc1_] = null;
            }
            _loc1_++;
         }
         this.indicatorClips = null;
      }
   }
}

