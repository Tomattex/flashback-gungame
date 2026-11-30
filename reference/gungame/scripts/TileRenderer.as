// Readable reference copy - original obfuscated name: §_-VU§
package
{
   import caurina_transitions.Tweener;
   import levels.*;
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.filters.ColorMatrixFilter;
   import flash.geom.ColorTransform;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.net.URLRequest;
   import flash.utils.getDefinitionByName;
   
   public class TileRenderer extends MovieClip
   {
      
      public static var clearCanvasWithFillRect:Boolean = false;
      
      public static var lockCanvasWhileDrawing:Boolean = false;
      
      public static var drawMarginTiles:Number = 3;
      
      public static var aboveLightFactor:Number = 0.4;
      
      public static var belowLightFactor:Number = 0.1;
      
      public static var unusedLightFactor:Number = 0.5;
      
      private var canvasBitmap:Bitmap;
      
      private var levelModel:LevelData;
      
      private var tileShapeList:Array;
      
      private var sceneryBitmapList:Array;
      
      private var sceneryGhostBitmapList:Array;
      
      private var spawnpointBitmapList:Array;
      
      private var mediumTileList:Array;
      
      private var flagsContainer:Sprite;
      
      private var tilesetBaseURL:String = "http://www.multiplayer.gg/gungame/graphics/tilesets/";
      
      private var isTilesetReady:Boolean = false;
      
      private var _loader:TileLoader;
      
      private var currentCameraPoint:Point;
      
      private var nextSceneryTileIndex:Number;
      
      private var crackTexture:BitmapData = new BitmapCrackTexture();
      
      private var blockConnectsTo:Array;
      
      private var lastDrawnCameraPoint:Point = new Point();
      
      private var _showDestroyedBlocks:Boolean = false;
      
      private var blankCanvas850:Bitmap = new Bitmap(new BitmapData(850,600,true,0));
      
      private var blankCanvasLarge:Bitmap = new Bitmap(new BitmapData(1680,1050,true,0));
      
      private var deadBlockBitmap:BitmapData = new gp1_dead();
      
      private var flag1Bitmap:BitmapData = new gp1_f_1();
      
      private var flag2Bitmap:BitmapData = new gp1_f_2();
      
      private var flagBaseBitmap:BitmapData = new gp1_f_b();
      
      private var drawCounter:Number = 0;
      
      public var isRenderingEnabled:Boolean = true;
      
      public function TileRenderer(param1:LevelData)
      {
         super();
         this.levelModel = param1;
         this.initTileShapeList();
         this.initBlockConnectivity();
         this.spawnpointBitmapList = [new gp1_p_0(),new gp1_p_1(),new gp1_p_2()];
         this.buildEmbeddedTileset();
         addEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
         this.canvasBitmap = new Bitmap(new BitmapData(StageSize.stageWidth,StageSize.fullStageHeight,true,0));
         addChild(this.canvasBitmap);
         StageSize.addEventListener("stageResized",this.onStageResized);
         this.canvasBitmap.alpha = 0;
         Tweener.addTween(this.canvasBitmap,{
            "alpha":1,
            "time":0.4,
            "transition":"linear"
         });
      }
      
      private function onStageResized(param1:Event) : *
      {
         removeChild(this.canvasBitmap);
         this.canvasBitmap = null;
         this.canvasBitmap = new Bitmap(new BitmapData(StageSize.stageWidth,StageSize.fullStageHeight,true,0));
         addChild(this.canvasBitmap);
      }
      
      private function initBlockConnectivity() : *
      {
         this.blockConnectsTo = new Array();
         this.blockConnectsTo[1] = [false,true,true,true,false,false,false,false,true,false];
         this.blockConnectsTo[2] = [false,true,true,true,false,false,false,false,true,false];
         this.blockConnectsTo[3] = [false,true,true,true,false,false,false,false,true,false];
         this.blockConnectsTo[4] = [false,false,false,false,true,false,false,false,false,false];
         this.blockConnectsTo[5] = [false,false,false,false,false,true,false,false,false,false];
         this.blockConnectsTo[6] = [false,false,false,false,false,true,false,false,false,false];
         this.blockConnectsTo[7] = [false,false,false,false,false,true,false,false,false,false];
         this.blockConnectsTo[8] = [false,true,true,true,false,false,false,false,true,false];
         this.blockConnectsTo[9] = [false,false,false,false,false,false,false,false,false,true];
      }
      
      public function cameraMoved(param1:Point) : *
      {
         this.currentCameraPoint = new Point(param1.x,param1.y);
      }
      
      private function handleEnterFrame(param1:Event) : *
      {
         if(Boolean(this.currentCameraPoint && this.cameraAtLeast1PixelDifferent() && this.isTilesetReady) && Boolean(!GunGameMain.isHeadlessMode) && this.isRenderingEnabled)
         {
            this.drawVisibleTiles();
            this.lastDrawnCameraPoint.x = this.currentCameraPoint.x;
            this.lastDrawnCameraPoint.y = this.currentCameraPoint.y;
            this.drawCounter += 2;
         }
      }
      
      private function cameraAtLeast1PixelDifferent() : Boolean
      {
         return true;
      }
      
      private function setRectangle(param1:Rectangle, param2:Number, param3:Number, param4:Number, param5:Number) : Rectangle
      {
         param1.x = param2;
         param1.y = param3;
         param1.width = param4;
         param1.height = param5;
         return param1;
      }
      
      private function setPoint(param1:Point, param2:Number, param3:Number) : Point
      {
         param1.x = param2;
         param1.y = param3;
         return param1;
      }
      
      private function drawVisibleTiles() : *
      {
         var tempRectangle:Rectangle;
         var tempPoint:Point;
         var m:*;
         var n:*;
         var o:*;
         var i:* = undefined;
         var k:* = undefined;
         var tileBMD:BitmapData = null;
         var grassOffset:Number = NaN;
         var crackBMD:BitmapData = null;
         var determineAnimationDraw:Function = function():*
         {
            return true;
         };
         var brickSize:Number = this.levelModel.brickSize;
         var brickArray:Array = this.levelModel.brickArray;
         var drawLeft:Number = Math.floor((this.currentCameraPoint.x - (StageSize.stageWidth / 2 - 850 / 2)) / brickSize) - drawMarginTiles;
         var drawRight:Number = Math.ceil((this.currentCameraPoint.x + StageSize.stageWidth) / brickSize) + drawMarginTiles;
         var drawTop:Number = Math.floor((this.currentCameraPoint.y - (StageSize.playAreaHeight / 2 - 500 / 2)) / brickSize) - drawMarginTiles;
         var drawBottom:Number = Math.ceil((this.currentCameraPoint.y + StageSize.playAreaHeight) / brickSize) + drawMarginTiles;
         drawLeft = Math.min(Math.max(drawLeft,0),this.levelModel.levelWidth - 1);
         drawRight = Math.min(Math.max(drawRight,0),this.levelModel.levelWidth - 1);
         drawTop = Math.min(Math.max(drawTop,0),this.levelModel.levelHeight - 1);
         drawBottom = Math.min(Math.max(drawBottom,0),this.levelModel.levelHeight - 1);
         if(lockCanvasWhileDrawing)
         {
            this.canvasBitmap.bitmapData.lock();
         }
         tempRectangle = new Rectangle();
         tempPoint = new Point();
         if(clearCanvasWithFillRect)
         {
            this.canvasBitmap.bitmapData.fillRect(new Rectangle(0,0,this.canvasBitmap.width,this.canvasBitmap.height),0);
         }
         else if(StageSize.stageWidth == 850)
         {
            this.canvasBitmap.bitmapData.copyPixels(this.blankCanvas850.bitmapData,this.setRectangle(tempRectangle,0,0,this.canvasBitmap.width,this.canvasBitmap.height),this.setPoint(tempPoint,0,0));
         }
         else
         {
            this.canvasBitmap.bitmapData.copyPixels(this.blankCanvasLarge.bitmapData,this.setRectangle(tempRectangle,0,0,this.canvasBitmap.width,this.canvasBitmap.height),this.setPoint(tempPoint,0,0));
         }
         i = drawTop;
         while(i <= drawBottom)
         {
            k = drawLeft;
            while(k <= drawRight)
            {
               if(Boolean(brickArray[k][i].block) && !brickArray[k][i].block.drawInFront)
               {
                  if(brickArray[k][i].block.health > 0 || this._showDestroyedBlocks)
                  {
                     if(determineAnimationDraw())
                     {
                        if(brickArray[k][i].block.health > 0)
                        {
                           tileBMD = brickArray[k][i].block.bitmapData;
                           grassOffset = this.getGrassOverhang(k,i);
                        }
                        else
                        {
                           tileBMD = this.deadBlockBitmap;
                           grassOffset = 5;
                        }
                        this.canvasBitmap.bitmapData.copyPixels(tileBMD,this.setRectangle(tempRectangle,0,0,tileBMD.width,tileBMD.height),this.setPoint(tempPoint,k * brickSize - this.currentCameraPoint.x - grassOffset,i * brickSize - this.currentCameraPoint.y),null,null,true);
                        if(brickArray[k][i].block.health < brickArray[k][i].block.fullHealth && brickArray[k][i].block.health > 0)
                        {
                           crackBMD = brickArray[k][i].block.crackBitmapDataLayered;
                           this.canvasBitmap.bitmapData.copyPixels(crackBMD,this.setRectangle(tempRectangle,0,0,crackBMD.width,crackBMD.height),this.setPoint(tempPoint,k * brickSize - this.currentCameraPoint.x,i * brickSize - this.currentCameraPoint.y),null,null,true);
                        }
                     }
                  }
               }
               k++;
            }
            i++;
         }
         i = drawTop;
         while(i <= drawBottom)
         {
            k = drawLeft;
            while(k <= drawRight)
            {
               if(determineAnimationDraw())
               {
                  if(brickArray[k][i].scenery)
                  {
                     if(Boolean(i + 1 < this.levelModel.levelHeight) && Boolean(brickArray[k][i + 1].block) && brickArray[k][i + 1].block.health <= 0)
                     {
                        if(this._showDestroyedBlocks)
                        {
                           tileBMD = this.sceneryGhostBitmapList[brickArray[k][i].scenery.type].bitmapData;
                           this.canvasBitmap.bitmapData.copyPixels(tileBMD,this.setRectangle(tempRectangle,0,0,tileBMD.width,tileBMD.height),this.setPoint(tempPoint,k * brickSize - this.currentCameraPoint.x,i * brickSize - this.currentCameraPoint.y),null,null,true);
                        }
                     }
                     else
                     {
                        tileBMD = brickArray[k][i].scenery.bitmapData;
                        this.canvasBitmap.bitmapData.copyPixels(tileBMD,this.setRectangle(tempRectangle,0,0,tileBMD.width,tileBMD.height),this.setPoint(tempPoint,k * brickSize - this.currentCameraPoint.x,i * brickSize - this.currentCameraPoint.y),null,null,true);
                     }
                  }
               }
               k++;
            }
            i++;
         }
         i = drawTop;
         while(i <= drawBottom)
         {
            k = drawLeft;
            while(k <= drawRight)
            {
               if(determineAnimationDraw())
               {
                  if(Boolean(brickArray[k][i].block) && Boolean(brickArray[k][i].block.drawInFront))
                  {
                     if(brickArray[k][i].block.health > 0 || this._showDestroyedBlocks)
                     {
                        if(brickArray[k][i].block.health > 0)
                        {
                           tileBMD = brickArray[k][i].block.bitmapData;
                           grassOffset = this.getGrassOverhang(k,i);
                        }
                        else
                        {
                           tileBMD = this.deadBlockBitmap;
                           grassOffset = 5;
                        }
                        this.canvasBitmap.bitmapData.copyPixels(tileBMD,this.setRectangle(tempRectangle,0,0,tileBMD.width,tileBMD.height),this.setPoint(tempPoint,k * brickSize - this.currentCameraPoint.x - grassOffset,i * brickSize - this.currentCameraPoint.y),null,null,true);
                        if(brickArray[k][i].block.health < brickArray[k][i].block.fullHealth && brickArray[k][i].block.health > 0)
                        {
                           crackBMD = brickArray[k][i].block.crackBitmapDataLayered;
                           this.canvasBitmap.bitmapData.copyPixels(crackBMD,this.setRectangle(tempRectangle,0,0,crackBMD.width,crackBMD.height),this.setPoint(tempPoint,k * brickSize - this.currentCameraPoint.x,i * brickSize - this.currentCameraPoint.y),null,null,true);
                        }
                     }
                  }
               }
               k++;
            }
            i++;
         }
         m = 0;
         while(m < this.levelModel.minimalSpawnpointList.length)
         {
            if(this.levelModel.minimalSpawnpointList[m].x >= drawLeft && this.levelModel.minimalSpawnpointList[m].x <= drawRight && this.levelModel.minimalSpawnpointList[m].y >= drawTop && this.levelModel.minimalSpawnpointList[m].y <= drawBottom)
            {
               this.canvasBitmap.bitmapData.copyPixels(this.spawnpointBitmapList[this.levelModel.minimalSpawnpointList[m].t],this.setRectangle(tempRectangle,0,0,this.spawnpointBitmapList[this.levelModel.minimalSpawnpointList[m].t].width,this.spawnpointBitmapList[this.levelModel.minimalSpawnpointList[m].t].height),this.setPoint(tempPoint,this.levelModel.minimalSpawnpointList[m].x * brickSize - this.currentCameraPoint.x,this.levelModel.minimalSpawnpointList[m].y * brickSize - this.currentCameraPoint.y),null,null,true);
            }
            m++;
         }
         n = 1;
         while(n < this.levelModel.flagBaseLocationArray.length)
         {
            if(this.levelModel.flagBaseLocationArray[n])
            {
               if(this.levelModel.flagBaseLocationArray[n].x >= drawLeft && this.levelModel.flagBaseLocationArray[n].x <= drawRight && this.levelModel.flagBaseLocationArray[n].y >= drawTop && this.levelModel.flagBaseLocationArray[n].y <= drawBottom)
               {
                  tileBMD = this.flagBaseBitmap;
                  this.canvasBitmap.bitmapData.copyPixels(tileBMD,this.setRectangle(tempRectangle,0,0,tileBMD.width,tileBMD.height),this.setPoint(tempPoint,this.levelModel.flagBaseLocationArray[n].x * brickSize - this.currentCameraPoint.x,this.levelModel.flagBaseLocationArray[n].y * brickSize - this.currentCameraPoint.y),null,null,true);
               }
            }
            n++;
         }
         o = 1;
         while(o < this.levelModel.flagLocationArray.length)
         {
            if(this.levelModel.flagLocationArray[o])
            {
               if(this.levelModel.flagLocationArray[o].x >= drawLeft && this.levelModel.flagLocationArray[o].x <= drawRight && this.levelModel.flagLocationArray[o].y >= drawTop && this.levelModel.flagLocationArray[o].y <= drawBottom)
               {
                  if(o == 1)
                  {
                     tileBMD = this.flag1Bitmap;
                  }
                  else
                  {
                     tileBMD = this.flag2Bitmap;
                  }
                  this.canvasBitmap.bitmapData.copyPixels(tileBMD,this.setRectangle(tempRectangle,0,0,tileBMD.width,tileBMD.height),this.setPoint(tempPoint,this.levelModel.flagLocationArray[o].x * brickSize - this.currentCameraPoint.x,this.levelModel.flagLocationArray[o].y * brickSize - this.currentCameraPoint.y),null,null,true);
               }
            }
            o++;
         }
         i = drawTop;
         while(i <= drawBottom)
         {
            k = drawLeft;
            while(k <= drawRight)
            {
               if(brickArray[k][i].medium)
               {
                  grassOffset = 0;
                  tileBMD = brickArray[k][i].medium.bitmapData;
                  this.canvasBitmap.bitmapData.copyPixels(tileBMD,this.setRectangle(tempRectangle,0,0,tileBMD.width,tileBMD.height),this.setPoint(tempPoint,k * brickSize - this.currentCameraPoint.x - grassOffset,i * brickSize - this.currentCameraPoint.y),null,null,true);
               }
               k++;
            }
            i++;
         }
         if(lockCanvasWhileDrawing)
         {
            this.canvasBitmap.bitmapData.unlock();
         }
      }
      
      private function getGrassOverhang(param1:Number, param2:Number) : Number
      {
         return (this.levelModel.brickArray[param1][param2].block.bitmapData.width - 32) / 2;
      }
      
      private function computeNeighbourKey(param1:Number, param2:Number) : BitmapData
      {
         var _loc9_:Number = NaN;
         var _loc3_:Boolean = false;
         var _loc4_:Boolean = false;
         var _loc5_:Boolean = false;
         var _loc6_:Boolean = false;
         var _loc7_:Boolean = false;
         if(_loc9_ == 2 || _loc9_ == 3)
         {
            _loc7_ = false;
         }
         var _loc8_:Array = this.levelModel.brickArray;
         _loc9_ = Number(_loc8_[param1][param2].block.type);
         var _loc10_:String = "";
         if(Boolean(param2 != 0) && Boolean(_loc8_[param1][param2 - 1].block) && (!_loc7_ || _loc8_[param1][param2 - 1].block.type == _loc9_))
         {
            _loc10_ += "t_";
            _loc3_ = true;
         }
         if(Boolean(param2 < this.levelModel.levelHeight - 1) && Boolean(_loc8_[param1][param2 + 1].block) && (!_loc7_ || _loc8_[param1][param2 + 1].block.type == _loc9_))
         {
            _loc10_ += "b_";
            _loc4_ = true;
         }
         if(Boolean(param1 != 0) && Boolean(_loc8_[param1 - 1][param2].block) && (!_loc7_ || _loc8_[param1 - 1][param2].block.type == _loc9_))
         {
            _loc10_ += "l_";
            _loc5_ = true;
         }
         if(Boolean(param1 < this.levelModel.levelWidth - 1) && Boolean(_loc8_[param1 + 1][param2].block) && (!_loc7_ || _loc8_[param1 + 1][param2].block.type == _loc9_))
         {
            _loc10_ += "r_";
            _loc6_ = true;
         }
         if(Boolean(_loc3_ && _loc5_ && param1 != 0 && param2 != 0) && Boolean(_loc8_[param1 - 1][param2 - 1].block) && (!_loc7_ || _loc8_[param1 - 1][param2 - 1].block.type == _loc9_))
         {
            _loc10_ += "tl_";
         }
         if(Boolean(_loc3_ && _loc6_ && param1 < this.levelModel.levelWidth - 1 && param2 != 0) && Boolean(_loc8_[param1 + 1][param2 - 1].block) && (!_loc7_ || _loc8_[param1 + 1][param2 - 1].block.type == _loc9_))
         {
            _loc10_ += "tr_";
         }
         if(Boolean(_loc4_ && _loc5_ && param1 != 0 && param2 < this.levelModel.levelHeight - 1) && Boolean(_loc8_[param1 - 1][param2 + 1].block) && (!_loc7_ || _loc8_[param1 - 1][param2 + 1].block.type == _loc9_))
         {
            _loc10_ += "bl_";
         }
         if(Boolean(_loc4_ && _loc6_ && param1 < this.levelModel.levelWidth - 1 && param2 < this.levelModel.levelHeight - 1) && Boolean(_loc8_[param1 + 1][param2 + 1].block) && (!_loc7_ || _loc8_[param1 + 1][param2 + 1].block.type == _loc9_))
         {
            _loc10_ += "br_";
         }
         _loc10_ = _loc10_.slice(0,-1);
         if(_loc10_ == "t_b_l_r_tl_tr_bl_br")
         {
            _loc10_ = "all";
         }
         if(_loc10_ == "")
         {
            _loc10_ = "none";
         }
         return new BitmapData(10,10);
      }
      
      private function initTileShapeList() : *
      {
         var _loc2_:Array = null;
         var _loc3_:* = undefined;
         this.tileShapeList = new Array();
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "all";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "b";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "b_l";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "b_l_bl";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "b_l_r";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "b_l_r_bl";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "b_l_r_bl_br";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "b_l_r_br";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "b_r";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "b_r_br";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "l";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "l_r";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "none";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "r";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_bl";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_tl";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_tl";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_tr";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_bl";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_br";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_tl_tr";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_tl_tr_bl";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_tl_tr_br";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_tl_bl_br";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_tr_bl_br";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_bl_br";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_tl_br";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_tr_bl";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_tr_br";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_r_tl_bl";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_l_tl_bl";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_r";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_r_br";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_r_tr";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_b_r_tr_br";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_l_r_tl";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_l_r_tr";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_l_r_tl_tr";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_l";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_l_tl";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_r";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_r_tr";
         this.tileShapeList.push(new Object());
         this.tileShapeList[this.tileShapeList.length - 1].string = "t_l_r";
         var _loc1_:* = 0;
         while(_loc1_ < this.tileShapeList.length)
         {
            _loc2_ = this.tileShapeList[_loc1_].string.split("_");
            this.tileShapeList[_loc1_].t = false;
            this.tileShapeList[_loc1_].b = false;
            this.tileShapeList[_loc1_].l = false;
            this.tileShapeList[_loc1_].r = false;
            this.tileShapeList[_loc1_].tl = false;
            this.tileShapeList[_loc1_].tr = false;
            this.tileShapeList[_loc1_].bl = false;
            this.tileShapeList[_loc1_].br = false;
            if(this.tileShapeList[_loc1_].string == "all")
            {
               this.tileShapeList[_loc1_].t = true;
               this.tileShapeList[_loc1_].b = true;
               this.tileShapeList[_loc1_].l = true;
               this.tileShapeList[_loc1_].r = true;
               this.tileShapeList[_loc1_].tl = true;
               this.tileShapeList[_loc1_].tr = true;
               this.tileShapeList[_loc1_].bl = true;
               this.tileShapeList[_loc1_].br = true;
            }
            _loc3_ = 0;
            while(_loc3_ < _loc2_.length)
            {
               switch(_loc2_[_loc3_])
               {
                  case "t":
                     this.tileShapeList[_loc1_].t = true;
                     break;
                  case "b":
                     this.tileShapeList[_loc1_].b = true;
                     break;
                  case "l":
                     this.tileShapeList[_loc1_].l = true;
                     break;
                  case "r":
                     this.tileShapeList[_loc1_].r = true;
                     break;
                  case "tl":
                     this.tileShapeList[_loc1_].tl = true;
                     break;
                  case "tr":
                     this.tileShapeList[_loc1_].tr = true;
                     break;
                  case "bl":
                     this.tileShapeList[_loc1_].bl = true;
                     break;
                  case "br":
                     this.tileShapeList[_loc1_].br = true;
               }
               _loc3_++;
            }
            _loc1_++;
         }
         this.mediumTileList = new Array();
      }
      
      private function loadTilesetFromServer() : *
      {
         var _loc2_:String = null;
         var _loc1_:* = 0;
         while(_loc1_ < this.tileShapeList.length)
         {
            _loc2_ = this.tilesetBaseURL + this.levelModel.tilesetName + "/" + this.levelModel.tilesetName + this.levelModel.tilesetNumber + "/" + this.levelModel.tilesetName + this.levelModel.tilesetNumber + "_" + this.tileShapeList[_loc1_].string + ".gif";
            this._loader = new TileLoader();
            this._loader.tileID = _loc1_;
            this._loader.contentLoaderInfo.addEventListener(Event.COMPLETE,this.brickDataLoadComplete,false,0,true);
            this._loader.load(new URLRequest(_loc2_));
            _loc1_++;
         }
         this.sceneryBitmapList = new Array();
         this.sceneryGhostBitmapList = new Array();
         this.nextSceneryTileIndex = 0;
         this.loadSceneryTile(this.nextSceneryTileIndex);
      }
      
      private function loadSceneryTile(param1:Number) : *
      {
         var _loc2_:String = this.tilesetBaseURL + this.levelModel.tilesetName + "/" + this.levelModel.tilesetName + this.levelModel.tilesetNumber + "/" + this.levelModel.tilesetName + this.levelModel.tilesetNumber + "_s_" + String(param1) + ".gif";
         this._loader = new TileLoader();
         this._loader.tileID = param1;
         this._loader.contentLoaderInfo.addEventListener(Event.COMPLETE,this.onSceneryTileLoaded,false,0,true);
         this._loader.contentLoaderInfo.addEventListener(IOErrorEvent.IO_ERROR,this.onSceneryTileLoadError,false,0,true);
         this._loader.load(new URLRequest(_loc2_));
         ++this.nextSceneryTileIndex;
      }
      
      private function onSceneryTileLoadError(param1:IOErrorEvent) : *
      {
         this.refreshAllTiles();
         this.isTilesetReady = true;
      }
      
      private function onSceneryTileLoaded(param1:Event) : *
      {
         var _loc2_:Number = Number(param1.target.loader.tileID);
         this.sceneryBitmapList[_loc2_] = new Object();
         this.sceneryBitmapList[_loc2_].bitmapData = param1.target.content.bitmapData;
         this.loadSceneryTile(this.nextSceneryTileIndex);
      }
      
      private function buildEmbeddedTileset() : *
      {
         var _loc1_:Class = null;
         var _loc2_:Class = null;
         var _loc3_:* = undefined;
         var _loc5_:Number = NaN;
         var _loc6_:Rectangle = null;
         var _loc7_:ColorTransform = null;
         var _loc8_:Array = null;
         this.sceneryBitmapList = new Array();
         this.sceneryGhostBitmapList = new Array();
         _loc3_ = 0;
         while(_loc3_ < 25)
         {
            _loc1_ = getDefinitionByName("gp1_s_" + String(_loc3_)) as Class;
            this.sceneryBitmapList[_loc3_] = new Object();
            this.sceneryBitmapList[_loc3_].bitmapData = new _loc1_();
            this.sceneryBitmapList[_loc3_].bitmapData.colorTransform(new Rectangle(0,0,this.sceneryBitmapList[_loc3_].bitmapData.width,this.sceneryBitmapList[_loc3_].bitmapData.height),new ColorTransform(this.levelModel.sceneryBrightness,this.levelModel.sceneryBrightness,this.levelModel.sceneryBrightness,1));
            this.sceneryGhostBitmapList[_loc3_] = new Object();
            this.sceneryGhostBitmapList[_loc3_].bitmapData = new _loc1_();
            this.sceneryGhostBitmapList[_loc3_].bitmapData.colorTransform(new Rectangle(0,0,this.sceneryBitmapList[_loc3_].bitmapData.width,this.sceneryBitmapList[_loc3_].bitmapData.height),new ColorTransform(this.levelModel.sceneryBrightness,this.levelModel.sceneryBrightness,this.levelModel.sceneryBrightness,1));
            _loc6_ = new Rectangle(0,0,this.sceneryGhostBitmapList[_loc3_].bitmapData.width,this.sceneryGhostBitmapList[_loc3_].bitmapData.height);
            _loc7_ = new ColorTransform();
            _loc7_.alphaMultiplier = 0.5;
            this.sceneryGhostBitmapList[_loc3_].bitmapData.colorTransform(_loc6_,_loc7_);
            _loc3_++;
         }
         var _loc4_:BitmapData = new BitmapTileMask32();
         _loc3_ = 0;
         while(_loc3_ < this.tileShapeList.length)
         {
            _loc1_ = getDefinitionByName("gp1_" + this.tileShapeList[_loc3_].string) as Class;
            this.tileShapeList[_loc3_].bitmapData = [null,new _loc1_(),new _loc1_(),new _loc1_(),new gp1_crate(),new gp1_upboost(),new gp1_leftboost(),new gp1_rightboost(),new _loc1_()];
            _loc8_ = new Array();
            _loc8_ = _loc8_.concat([1,0,0,0,0]);
            _loc8_ = _loc8_.concat([0,1,0,0,0]);
            _loc8_ = _loc8_.concat([0,0,2,0,0]);
            _loc8_ = _loc8_.concat([0,0,0,1,0]);
            this.tileShapeList[_loc3_].bitmapData[2].applyFilter(this.tileShapeList[_loc3_].bitmapData[2],this.tileShapeList[_loc3_].bitmapData[2].rect,new Point(),new ColorMatrixFilter(_loc8_));
            _loc8_ = new Array();
            _loc8_ = _loc8_.concat([1.5,0,0,0,0]);
            _loc8_ = _loc8_.concat([0,1,0,0,0]);
            _loc8_ = _loc8_.concat([0,0,1,0,0]);
            _loc8_ = _loc8_.concat([0,0,0,1,0]);
            this.tileShapeList[_loc3_].bitmapData[3].applyFilter(this.tileShapeList[_loc3_].bitmapData[3],this.tileShapeList[_loc3_].bitmapData[3].rect,new Point(),new ColorMatrixFilter(_loc8_));
            _loc5_ = (this.tileShapeList[_loc3_].bitmapData[8].width - 32) / 2;
            this.tileShapeList[_loc3_].bitmapData[8].copyPixels(_loc4_,new Rectangle(0,0,_loc4_.width,_loc4_.height),new Point(_loc5_,0),null,null,true);
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < this.mediumTileList.length)
         {
            if(!this.mediumTileList[_loc3_].t)
            {
               _loc2_ = gp1_waterwavey;
            }
            else
            {
               _loc2_ = gp1_waterfull;
            }
            this.mediumTileList[_loc3_].bitmapData = [null,new _loc2_()];
            _loc3_++;
         }
         this.refreshAllTiles();
         this.isTilesetReady = true;
      }
      
      private function brickDataLoadComplete(param1:Event) : *
      {
         var _loc2_:Number = Number(param1.target.loader.tileID);
         this.tileShapeList[_loc2_].bitmapData = [null,param1.target.content.bitmapData.clone(),param1.target.content.bitmapData.clone(),param1.target.content.bitmapData.clone(),new gp1_crate(),new gp1_upboost()];
         var _loc3_:Array = new Array();
         _loc3_ = _loc3_.concat([1,0,0,0,0]);
         _loc3_ = _loc3_.concat([0,1,0,0,0]);
         _loc3_ = _loc3_.concat([0,0,2,0,0]);
         _loc3_ = _loc3_.concat([0,0,0,1,0]);
         this.tileShapeList[_loc2_].bitmapData[2].applyFilter(this.tileShapeList[_loc2_].bitmapData[2],this.tileShapeList[_loc2_].bitmapData[2].rect,new Point(),new ColorMatrixFilter(_loc3_));
         _loc3_ = new Array();
         _loc3_ = _loc3_.concat([1.5,0,0,0,0]);
         _loc3_ = _loc3_.concat([0,1,0,0,0]);
         _loc3_ = _loc3_.concat([0,0,1,0,0]);
         _loc3_ = _loc3_.concat([0,0,0,1,0]);
         this.tileShapeList[_loc2_].bitmapData[3].applyFilter(this.tileShapeList[_loc2_].bitmapData[3],this.tileShapeList[_loc2_].bitmapData[3].rect,new Point(),new ColorMatrixFilter(_loc3_));
      }
      
      private function refreshAllTiles() : *
      {
         var _loc2_:* = undefined;
         var _loc1_:* = 0;
         while(_loc1_ < this.levelModel.levelWidth)
         {
            _loc2_ = 0;
            while(_loc2_ < this.levelModel.levelHeight)
            {
               if(this.levelModel.brickArray[_loc1_][_loc2_].block)
               {
                  this.updateBlockTile(_loc1_,_loc2_);
               }
               if(this.levelModel.brickArray[_loc1_][_loc2_].scenery)
               {
                  this.updateSceneryTile(_loc1_,_loc2_);
               }
               if(this.levelModel.brickArray[_loc1_][_loc2_].medium)
               {
                  this.updateMediumTile(_loc1_,_loc2_);
               }
               _loc2_++;
            }
            _loc1_++;
         }
      }
      
      public function refreshTilesAround(param1:Number, param2:Number) : *
      {
         var _loc3_:* = undefined;
         var _loc4_:* = undefined;
         if(this.isTilesetReady)
         {
            _loc3_ = -3;
            while(_loc3_ <= 3)
            {
               _loc4_ = -3;
               while(_loc4_ <= 3)
               {
                  if(param1 + _loc3_ >= 0 && param1 + _loc3_ < this.levelModel.levelWidth && param2 + _loc4_ >= 0 && param2 + _loc4_ < this.levelModel.levelHeight)
                  {
                     if(this.levelModel.brickArray[param1 + _loc3_][param2 + _loc4_].block)
                     {
                        this.updateBlockTile(param1 + _loc3_,param2 + _loc4_);
                     }
                     if(this.levelModel.brickArray[param1 + _loc3_][param2 + _loc4_].medium)
                     {
                        this.updateMediumTile(param1 + _loc3_,param2 + _loc4_);
                     }
                  }
                  _loc4_++;
               }
               _loc3_++;
            }
         }
      }
      
      private function updateBlockTile(param1:Number, param2:Number) : *
      {
         var _loc3_:Boolean = false;
         var _loc4_:Boolean = false;
         var _loc5_:Boolean = false;
         var _loc6_:Boolean = false;
         var _loc7_:Boolean = false;
         var _loc8_:Boolean = false;
         var _loc9_:Boolean = false;
         var _loc10_:Boolean = false;
         var _loc13_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc23_:BitmapData = null;
         var _loc24_:Number = NaN;
         var _loc11_:Number = Number(this.levelModel.brickArray[param1][param2].block.type);
         var _loc12_:Array = new Array();
         _loc12_.push({
            "offset":new Point(0,-1),
            "result":false
         });
         _loc12_.push({
            "offset":new Point(0,1),
            "result":false
         });
         _loc12_.push({
            "offset":new Point(-1,0),
            "result":false
         });
         _loc12_.push({
            "offset":new Point(1,0),
            "result":false
         });
         _loc12_.push({
            "offset":new Point(-1,1),
            "result":false
         });
         _loc12_.push({
            "offset":new Point(1,1),
            "result":false
         });
         _loc12_.push({
            "offset":new Point(-1,-1),
            "result":false
         });
         _loc12_.push({
            "offset":new Point(1,-1),
            "result":false
         });
         var _loc16_:* = 0;
         while(_loc16_ < _loc12_.length)
         {
            _loc13_ = Number(_loc12_[_loc16_].offset.x);
            _loc14_ = Number(_loc12_[_loc16_].offset.y);
            if(this.isAxisInBounds("x",param1 + _loc13_) && this.isAxisInBounds("y",param2 + _loc14_))
            {
               if(Boolean(this.levelModel.brickArray[param1 + _loc13_][param2 + _loc14_].block) && Boolean(this.levelModel.brickArray[param1 + _loc13_][param2 + _loc14_].block.health > 0) && Boolean(this.blockConnectsTo[_loc11_][this.levelModel.brickArray[param1 + _loc13_][param2 + _loc14_].block.type]))
               {
                  _loc12_[_loc16_].result = true;
               }
            }
            _loc16_++;
         }
         _loc3_ = Boolean(_loc12_[0].result);
         _loc4_ = Boolean(_loc12_[1].result);
         _loc5_ = Boolean(_loc12_[2].result);
         _loc6_ = Boolean(_loc12_[3].result);
         _loc7_ = Boolean(_loc12_[4].result);
         _loc8_ = Boolean(_loc12_[5].result);
         _loc9_ = Boolean(_loc12_[6].result);
         _loc10_ = Boolean(_loc12_[7].result);
         var _loc17_:* = 0;
         while(_loc17_ < this.tileShapeList.length)
         {
            if(this.tileShapeList[_loc17_].t == _loc3_ && this.tileShapeList[_loc17_].b == _loc4_ && this.tileShapeList[_loc17_].l == _loc5_ && this.tileShapeList[_loc17_].r == _loc6_)
            {
               if(!(_loc5_ && _loc4_ && this.tileShapeList[_loc17_].bl != _loc7_))
               {
                  if(!(_loc6_ && _loc4_ && this.tileShapeList[_loc17_].br != _loc8_))
                  {
                     if(!(_loc5_ && _loc3_ && this.tileShapeList[_loc17_].tl != _loc9_))
                     {
                        if(!(_loc6_ && _loc3_ && this.tileShapeList[_loc17_].tr != _loc10_))
                        {
                           _loc23_ = this.tileShapeList[_loc17_].bitmapData[_loc11_].clone();
                           _loc24_ = this.computeLightness(param1,param2);
                           _loc23_.colorTransform(new Rectangle(0,0,_loc23_.width,_loc23_.height),new ColorTransform(_loc24_,_loc24_,_loc24_,1));
                           this.levelModel.brickArray[param1][param2].block.bitmapData = _loc23_;
                           break;
                        }
                     }
                  }
               }
            }
            _loc17_++;
         }
         var _loc18_:Number = Math.floor(this.crackTexture.width / this.levelModel.brickSize);
         var _loc19_:Number = Math.floor(this.crackTexture.height / this.levelModel.brickSize);
         var _loc20_:Number = param1 % _loc18_ * this.levelModel.brickSize;
         var _loc21_:Number = param2 % _loc19_ * this.levelModel.brickSize;
         var _loc22_:BitmapData = new BitmapData(this.levelModel.brickSize,this.levelModel.brickSize,true,0);
         _loc22_.copyPixels(this.crackTexture,new Rectangle(_loc20_,_loc21_,32,32),new Point(0,0),null,null,true);
         this.levelModel.brickArray[param1][param2].block.crackBitmapDataOriginal = _loc22_;
         if(!this.levelModel.brickArray[param1][param2].block.crackBitmapDataLayered)
         {
            this.levelModel.brickArray[param1][param2].block.crackBitmapDataLayered = _loc22_.clone();
         }
      }
      
      public function updateSceneryTile(param1:Number, param2:Number) : *
      {
         var _loc3_:Number = Number(this.levelModel.brickArray[param1][param2].scenery.type);
         var _loc4_:BitmapData = this.sceneryBitmapList[_loc3_].bitmapData;
         this.levelModel.brickArray[param1][param2].scenery.bitmapData = _loc4_;
      }
      
      public function updateMediumTile(param1:Number, param2:Number) : *
      {
         var _loc4_:BitmapData = null;
         var _loc5_:Class = null;
         var _loc3_:Boolean = false;
         if(this.isAxisInBounds("x",param1) && this.isAxisInBounds("y",param2 - 1))
         {
            if(this.levelModel.brickArray[param1][param2 - 1].medium)
            {
               _loc3_ = true;
            }
         }
         if(_loc3_)
         {
            _loc5_ = gp1_waterfull;
         }
         else
         {
            _loc5_ = gp1_waterwavey;
         }
         _loc4_ = new _loc5_();
         var _loc6_:Number = this.computeLightness(param1,param2);
         _loc4_.colorTransform(new Rectangle(0,0,_loc4_.width,_loc4_.height),new ColorTransform(_loc6_,_loc6_,_loc6_,1));
         this.levelModel.brickArray[param1][param2].medium.bitmapData = _loc4_;
      }
      
      public function redrawAllTiles() : *
      {
         this.refreshAllTiles();
      }
      
      private function computeLightness(param1:Number, param2:Number) : Number
      {
         var baseLightness:Number;
         var belowLightness:Number;
         var aboveLightness:Number;
         var brickArray:Array = null;
         var levelWidth:Number = NaN;
         var levelHeight:Number = NaN;
         var k:* = undefined;
         var x:Number = param1;
         var y:Number = param2;
         var somethingThereAffectingLight:Function = function(param1:Number, param2:Number):Boolean
         {
            if(param1 < 0 || param1 >= levelWidth || param2 < 0 || param2 >= levelHeight)
            {
               return false;
            }
            if(Boolean(brickArray[param1][param2].block) && Boolean(brickArray[param1][param2].block.affectsLight) && brickArray[param1][param2].block.health > 0)
            {
               return true;
            }
            if(Boolean(brickArray[param1][param2].medium) && Boolean(brickArray[param1][param2].medium.affectsLight))
            {
               return true;
            }
            return false;
         };
         brickArray = this.levelModel.brickArray;
         levelWidth = this.levelModel.levelWidth;
         levelHeight = this.levelModel.levelHeight;
         var aboveVacantCount:Number = 0;
         var belowVacantCount:Number = 0;
         var lightnessLevel:* = 3;
         var i:* = -lightnessLevel;
         while(i <= lightnessLevel)
         {
            k = -lightnessLevel;
            while(k <= lightnessLevel)
            {
               if(!somethingThereAffectingLight(x + i,y + k))
               {
                  if(k < 0)
                  {
                     aboveVacantCount++;
                  }
                  else
                  {
                     belowVacantCount++;
                  }
               }
               k++;
            }
            i++;
         }
         baseLightness = this.levelModel.blockBaseBrightness;
         belowLightness = belowVacantCount / 27 * belowLightFactor;
         aboveLightness = aboveVacantCount / 21 * aboveLightFactor;
         return baseLightness + aboveLightness + belowLightness;
      }
      
      private function isAxisInBounds(param1:String, param2:int) : Boolean
      {
         if(param2 < 0)
         {
            return false;
         }
         if(param1 == "x")
         {
            if(param2 >= this.levelModel.levelWidth)
            {
               return false;
            }
         }
         if(param1 == "y")
         {
            if(param2 >= this.levelModel.levelHeight)
            {
               return false;
            }
         }
         return true;
      }
      
      public function setFlagPosition(param1:Number, param2:Point) : *
      {
      }
      
      public function removeFlagGraphic(param1:Number) : *
      {
      }
      
      public function rebuildTileset() : *
      {
         this.buildEmbeddedTileset();
      }
      
      public function changeLevel(param1:LevelData) : *
      {
         this.levelModel = null;
         this.levelModel = param1;
         this.refreshAllTiles();
      }
      
      public function destroy() : *
      {
         this.levelModel = null;
         removeEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
      }
      
      public function get flagsSprite() : Sprite
      {
         return this.flagsContainer;
      }
      
      public function get sceneryBitmapDataArray() : Array
      {
         return this.sceneryBitmapList;
      }
      
      public function get tileBitmapDataArray() : Array
      {
         return this.tileShapeList;
      }
      
      public function get spawnpointBitmapDataArray() : Array
      {
         return this.spawnpointBitmapList;
      }
      
      public function set showDestroyedBlocks(param1:Boolean) : *
      {
         this._showDestroyedBlocks = param1;
      }
   }
}

