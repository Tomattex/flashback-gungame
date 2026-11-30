// Readable reference copy - original obfuscated name: §_-R8§.§_-bx§
package emblems
{
   import bit101_components.ColorChooser;
   import mainmenu.CloseButton;
   import dialogs.OptionButton;
   import network.RoomListCellRenderer;
   import events.CheckboxEvent;
   import events.ValueChangedEvent;
   import fl.controls.DataGrid;
   import fl.data.DataProvider;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1941")]
   public class EmblemEditor extends MovieClip
   {
      
      public var xslider:EmblemSlider;
      
      public var layerList:DataGrid;
      
      public var noLayerOverlay:MovieClip;
      
      public var scaleslider:EmblemSlider;
      
      public var rotationslider:EmblemSlider;
      
      public var flipybox:ToggleCheckbox;
      
      public var returnbutton:CloseButton;
      
      public var yslider:EmblemSlider;
      
      public var flipxbox:ToggleCheckbox;
      
      private var currentEmblemData:EmblemData;
      
      private var emblemPreview:EmblemView;
      
      private var selectedLayerIndex:Number = 0;
      
      private var shapePicker:EmblemShapePicker;
      
      private var layerColorPicker:ColorChooser;
      
      private var moveLayerUpButton:OptionButton;
      
      private var moveLayerDownButton:OptionButton;
      
      private var chooseShapeButton:OptionButton;
      
      private var clearShapeButton:OptionButton;
      
      private var discardButton:OptionButton;
      
      private var saveButton:OptionButton;
      
      private var layerUnlockLevels:Array = [1,1,1,2,3,4,6,8,10,12,14,16,18,20,23,26,29,32,35,40,45,50,55,60,65,70,75,80,85,90,95,100];
      
      private var editorClanLevel:Number;
      
      public function EmblemEditor(param1:EmblemData = null, param2:Number = 1)
      {
         super();
         if(!param1)
         {
            this.currentEmblemData = new EmblemData();
         }
         else
         {
            this.currentEmblemData = param1.clone();
         }
         this.emblemPreview = new EmblemView(this.currentEmblemData);
         this.emblemPreview.draw();
         addChild(this.emblemPreview);
         this.emblemPreview.x = 495;
         this.emblemPreview.y = 17;
         this.editorClanLevel = param2;
         this.layerList.addEventListener(Event.CHANGE,this.onLayerListChange);
         this.layerList.showHeaders = true;
         this.layerList.headerHeight = 0;
         this.layerList.resizableColumns = false;
         this.layerList.setStyle("cellRenderer",RoomListCellRenderer);
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.size = 12;
         _loc3_.color = 16777215;
         _loc3_.bold = true;
         _loc3_.font = "nevis";
         this.layerList.setRendererStyle("textFormat",_loc3_);
         this.layerList.columns = ["idvis","label"];
         this.layerList.columns[0].width = 50;
         this.layerList.rowHeight = 20;
         this.layerList.setStyle("fontFamily","NevisFont");
         this.layerColorPicker = new ColorChooser(this,121,283,0,this.onLayerColorChanged);
         this.layerColorPicker.usePopup = true;
         this.syncControlsToLayer();
         this.refreshLayerList();
         this.flipxbox.addEventListener(CheckboxEvent.CHANGED,this.onFlipCheckboxChanged);
         this.flipybox.addEventListener(CheckboxEvent.CHANGED,this.onFlipCheckboxChanged);
         this.moveLayerUpButton = new OptionButton("green","Move Up",true);
         addChild(this.moveLayerUpButton);
         this.moveLayerUpButton.x = 318;
         this.moveLayerUpButton.y = 168;
         this.moveLayerUpButton.name = "moveupbutton";
         this.moveLayerDownButton = new OptionButton("green","Move Down",true);
         addChild(this.moveLayerDownButton);
         this.moveLayerDownButton.x = 318;
         this.moveLayerDownButton.y = 215;
         this.moveLayerDownButton.name = "movedownbutton";
         this.chooseShapeButton = new OptionButton("green","Choose Shape",true);
         addChild(this.chooseShapeButton);
         this.chooseShapeButton.x = 318;
         this.chooseShapeButton.y = 33;
         this.clearShapeButton = new OptionButton("red","Clear Shape",true);
         addChild(this.clearShapeButton);
         this.clearShapeButton.x = 318;
         this.clearShapeButton.y = 81;
         this.discardButton = new OptionButton("red","Discard");
         addChild(this.discardButton);
         this.discardButton.x = 256;
         this.discardButton.y = 500;
         this.saveButton = new OptionButton("green","Save");
         addChild(this.saveButton);
         this.saveButton.x = 485;
         this.saveButton.y = 500;
         this.chooseShapeButton.addEventListener(MouseEvent.CLICK,this.onChooseShapeClicked);
         this.clearShapeButton.addEventListener(MouseEvent.CLICK,this.onClearShapeClicked);
         this.moveLayerUpButton.addEventListener(MouseEvent.CLICK,this.onMoveLayerClicked);
         this.moveLayerDownButton.addEventListener(MouseEvent.CLICK,this.onMoveLayerClicked);
         this.saveButton.addEventListener(MouseEvent.CLICK,this.onSaveClicked);
         this.discardButton.addEventListener(MouseEvent.CLICK,this.onDiscardClicked);
         this.returnbutton.addEventListener(MouseEvent.CLICK,this.onDiscardClicked);
         setChildIndex(this.returnbutton,this.numChildren - 1);
         addEventListener(Event.ADDED_TO_STAGE,this.onAddedToStage);
         this.xslider.setUp(200,-100,400,1);
         this.yslider.setUp(200,-100,350,1);
         this.scaleslider.setUp(200,0.05,8,0.01);
         this.rotationslider.setUp(200,0,360,1);
         this.xslider.addEventListener(ValueChangedEvent.CHANGED,this.onTransformSliderChanged);
         this.yslider.addEventListener(ValueChangedEvent.CHANGED,this.onTransformSliderChanged);
         this.scaleslider.addEventListener(ValueChangedEvent.CHANGED,this.onTransformSliderChanged);
         this.rotationslider.addEventListener(ValueChangedEvent.CHANGED,this.onTransformSliderChanged);
         this.tabChildren = false;
         this.tabEnabled = false;
         setChildIndex(this.noLayerOverlay,this.numChildren - 1);
      }
      
      private function onLayerColorChanged(param1:Event) : *
      {
         this.currentEmblemData.emblemLayers[this.selectedLayerIndex].color = this.layerColorPicker.value;
         this.emblemPreview.draw();
      }
      
      private function onAddedToStage(param1:Event) : *
      {
         this.disableLayerControls();
      }
      
      private function onSaveClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new EmblemEditorEvent(EmblemEditorEvent.EMBLEM_SAVE,this.currentEmblemData));
      }
      
      private function onDiscardClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new EmblemEditorEvent(EmblemEditorEvent.EMBLEM_DISCARD,this.currentEmblemData));
      }
      
      private function onMoveLayerClicked(param1:MouseEvent) : *
      {
         if(!this.currentEmblemData.emblemLayers[this.selectedLayerIndex])
         {
            return;
         }
         switch(param1.target.name)
         {
            case "moveupbutton":
               if(this.selectedLayerIndex > 0)
               {
                  this.currentEmblemData.swapLayers(this.selectedLayerIndex,this.selectedLayerIndex - 1);
                  --this.selectedLayerIndex;
                  this.refreshLayerList();
                  this.layerList.selectedIndices = [this.selectedLayerIndex];
               }
               break;
            case "movedownbutton":
               if(this.selectedLayerIndex < 32 && this.editorClanLevel >= this.layerUnlockLevels[this.selectedLayerIndex + 1])
               {
                  this.currentEmblemData.swapLayers(this.selectedLayerIndex,this.selectedLayerIndex + 1);
                  this.selectedLayerIndex += 1;
                  this.refreshLayerList();
                  this.layerList.selectedIndices = [this.selectedLayerIndex];
               }
         }
         this.emblemPreview.draw();
      }
      
      private function onChooseShapeClicked(param1:MouseEvent) : *
      {
         this.openShapePicker();
      }
      
      private function openShapePicker() : *
      {
         this.shapePicker = new EmblemShapePicker();
         addChild(this.shapePicker);
         this.shapePicker.x = 100;
         this.shapePicker.y = 50;
         this.shapePicker.addEventListener(ShapeSelectedEvent.SELECTED,this.onShapeSelected);
      }
      
      private function closeShapePicker() : *
      {
         removeChild(this.shapePicker);
         this.shapePicker = null;
      }
      
      private function onShapeSelected(param1:ShapeSelectedEvent) : *
      {
         this.closeShapePicker();
         if(param1.id == -1)
         {
            return;
         }
         if(this.currentEmblemData.emblemLayers[this.selectedLayerIndex])
         {
            this.currentEmblemData.emblemLayers[this.selectedLayerIndex].vectorID = param1.id;
         }
         else
         {
            this.currentEmblemData.emblemLayers[this.selectedLayerIndex] = new EmblemDataLayer(param1.id);
         }
         this.enableLayerControls();
         this.syncControlsToLayer();
         this.emblemPreview.draw();
         this.refreshLayerList();
         this.layerList.selectedIndices = [this.selectedLayerIndex];
      }
      
      private function onClearShapeClicked(param1:MouseEvent) : *
      {
         this.currentEmblemData.clearLayer(this.selectedLayerIndex);
         this.disableLayerControls();
         this.emblemPreview.draw();
         this.refreshLayerList();
         this.layerList.selectedIndices = [this.selectedLayerIndex];
      }
      
      private function refreshLayerList() : *
      {
         var _loc1_:DataProvider = new DataProvider();
         var _loc2_:* = 0;
         while(_loc2_ < 32)
         {
            if(this.currentEmblemData.emblemLayers[_loc2_])
            {
               _loc1_.addItem({
                  "id":_loc2_,
                  "idvis":_loc2_ + 1,
                  "label":EmblemShapes.dictionary[this.currentEmblemData.emblemLayers[_loc2_].vectorID].name,
                  "enabled":true
               });
            }
            else if(this.editorClanLevel >= this.layerUnlockLevels[_loc2_])
            {
               _loc1_.addItem({
                  "id":_loc2_,
                  "idvis":_loc2_ + 1,
                  "label":"Empty",
                  "enabled":true
               });
            }
            else
            {
               _loc1_.addItem({
                  "id":_loc2_,
                  "idvis":_loc2_ + 1,
                  "label":"Unlocked at Lv" + String(this.layerUnlockLevels[_loc2_]),
                  "enabled":false
               });
            }
            _loc2_++;
         }
         this.layerList.removeAll();
         this.layerList.dataProvider = _loc1_;
      }
      
      private function disableLayerControls() : *
      {
         this.layerColorPicker.mouseEnabled = false;
         this.xslider.sliderEnabled = false;
         this.yslider.sliderEnabled = false;
         this.scaleslider.sliderEnabled = false;
         this.rotationslider.sliderEnabled = false;
         this.noLayerOverlay.visible = true;
      }
      
      private function enableLayerControls() : *
      {
         this.layerColorPicker.mouseEnabled = true;
         this.xslider.sliderEnabled = true;
         this.yslider.sliderEnabled = true;
         this.scaleslider.sliderEnabled = true;
         this.rotationslider.sliderEnabled = true;
         this.noLayerOverlay.visible = false;
      }
      
      private function onFlipCheckboxChanged(param1:CheckboxEvent) : *
      {
         switch(param1.target.name)
         {
            case "flipxbox":
               this.currentEmblemData.emblemLayers[this.selectedLayerIndex].flipX = param1.on;
               break;
            case "flipybox":
               this.currentEmblemData.emblemLayers[this.selectedLayerIndex].flipY = param1.on;
         }
         this.emblemPreview.draw();
      }
      
      private function onTransformSliderChanged(param1:ValueChangedEvent) : *
      {
         switch(param1.target.name)
         {
            case "xslider":
               this.currentEmblemData.emblemLayers[this.selectedLayerIndex].position.x = param1.newValue;
               break;
            case "yslider":
               this.currentEmblemData.emblemLayers[this.selectedLayerIndex].position.y = param1.newValue;
               break;
            case "scaleslider":
               this.currentEmblemData.emblemLayers[this.selectedLayerIndex].scale = param1.newValue;
               break;
            case "rotationslider":
               this.currentEmblemData.emblemLayers[this.selectedLayerIndex].rotation = param1.newValue;
         }
         this.emblemPreview.draw();
      }
      
      private function onLayerListChange(param1:Event) : *
      {
         if(this.editorClanLevel >= this.layerUnlockLevels[param1.target.selectedItem.id])
         {
            this.selectedLayerIndex = param1.target.selectedItem.id;
            if(this.currentEmblemData.emblemLayers[this.selectedLayerIndex])
            {
               this.enableLayerControls();
            }
            else
            {
               this.disableLayerControls();
            }
            this.syncControlsToLayer();
         }
      }
      
      private function syncControlsToLayer() : *
      {
         if(this.currentEmblemData.emblemLayers[this.selectedLayerIndex])
         {
            this.xslider.value = this.currentEmblemData.emblemLayers[this.selectedLayerIndex].position.x;
            this.yslider.value = this.currentEmblemData.emblemLayers[this.selectedLayerIndex].position.y;
            this.scaleslider.value = this.currentEmblemData.emblemLayers[this.selectedLayerIndex].scale;
            this.rotationslider.value = this.currentEmblemData.emblemLayers[this.selectedLayerIndex].rotation;
            this.layerColorPicker.value = this.currentEmblemData.emblemLayers[this.selectedLayerIndex].color;
            this.flipxbox.on = this.currentEmblemData.emblemLayers[this.selectedLayerIndex].flipX;
            this.flipybox.on = this.currentEmblemData.emblemLayers[this.selectedLayerIndex].flipY;
         }
      }
   }
}

