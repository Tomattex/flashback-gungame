// Readable reference copy - original obfuscated name: §_-JR§
package
{
   import events.*;
   import fl.controls.Slider;
   import fl.events.SliderEvent;
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.MouseEvent;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1077")]
   public class CharacterWindow extends MovieClip
   {
      
      public var headbrightness:Slider;
      
      public var legsbrightness:Slider;
      
      public var headbutton:MenuButton;
      
      public var bodysaturation:Slider;
      
      public var headsaturation:Slider;
      
      public var bodybrightness:Slider;
      
      public var headhue:Slider;
      
      public var bodyhue:Slider;
      
      public var legshue:Slider;
      
      public var headbox:MovieClip;
      
      public var savebutton:SimpleButton;
      
      public var legssaturation:Slider;
      
      public var blockbutton:MenuButton;
      
      public var blockbox:MovieClip;
      
      private var editedAppearance:ChampionGraphicData;
      
      private var avatarGraphic:ChampionGraphic;
      
      private var headPreviewGraphic:ChampionGraphic;
      
      private var headPreviewAppearance:ChampionGraphicData;
      
      public function CharacterWindow()
      {
         super();
         this.headbutton.addEventListener(MouseEvent.CLICK,this.openHeadPicker);
         this.headbox.visible = false;
         this.headbox.head0.addEventListener(MouseEvent.CLICK,this.headSelected);
         this.headbox.head1.addEventListener(MouseEvent.CLICK,this.headSelected);
         this.headbox.head2.addEventListener(MouseEvent.CLICK,this.headSelected);
         this.headbox.behindbutton.addEventListener(MouseEvent.CLICK,this.closeHeadPicker);
         this.savebutton.visible = false;
         this.headbox.behindbutton.useHandCursor = false;
         this.headPreviewAppearance = new ChampionGraphicData();
         this.editedAppearance = new ChampionGraphicData();
         this.editedAppearance.fromString(GunGameMain.localPlayerAccount.playerStats.currentSetup.toString());
         this.createChampionPreview();
         this.headhue.value = this.editedAppearance.headHSL[0];
         this.headsaturation.value = this.editedAppearance.headHSL[1];
         this.headbrightness.value = this.editedAppearance.headHSL[2];
         this.bodyhue.value = this.editedAppearance.torsoHSL[0];
         this.bodysaturation.value = this.editedAppearance.torsoHSL[1];
         this.bodybrightness.value = this.editedAppearance.torsoHSL[2];
         this.legshue.value = this.editedAppearance.legsHSL[0];
         this.legssaturation.value = this.editedAppearance.legsHSL[1];
         this.legsbrightness.value = this.editedAppearance.legsHSL[2];
         this.savebutton.addEventListener(MouseEvent.CLICK,this.onSaveClicked);
         this.headhue.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.headsaturation.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.headbrightness.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.bodyhue.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.bodysaturation.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.bodybrightness.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.legshue.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.legssaturation.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.legsbrightness.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         if(GunGameMain.domain != "www.multiplayer.gg")
         {
            this.blockbutton.addEventListener(MouseEvent.MOUSE_OVER,this.blockOver);
            this.blockbutton.addEventListener(MouseEvent.MOUSE_OUT,this.blockOut);
            this.blockbutton.addEventListener(MouseEvent.CLICK,this.openSitelockPage);
            this.blockbutton.visible = true;
         }
         else
         {
            this.blockbutton.visible = false;
         }
         this.blockbox.visible = false;
         this.__setProp_headhue_mainShop_CharacterWindow_Layer1_0();
         this.__setProp_headsaturation_mainShop_CharacterWindow_Layer1_0();
         this.__setProp_headbrightness_mainShop_CharacterWindow_Layer1_0();
         this.__setProp_bodyhue_mainShop_CharacterWindow_Layer1_0();
         this.__setProp_bodysaturation_mainShop_CharacterWindow_Layer1_0();
         this.__setProp_bodybrightness_mainShop_CharacterWindow_Layer1_0();
         this.__setProp_legshue_mainShop_CharacterWindow_Layer1_0();
         this.__setProp_legssaturation_mainShop_CharacterWindow_Layer1_0();
         this.__setProp_legsbrightness_mainShop_CharacterWindow_Layer1_0();
      }
      
      private function headSelected(param1:MouseEvent) : *
      {
         switch(param1.target.name)
         {
            case "head0":
               this.editedAppearance.headID = 0;
               this.headPreviewAppearance.headID = 0;
               break;
            case "head1":
               this.editedAppearance.headID = 1;
               this.headPreviewAppearance.headID = 1;
               break;
            case "head2":
               this.editedAppearance.headID = 2;
               this.headPreviewAppearance.headID = 2;
         }
         this.removeChampion();
         this.createChampionPreview();
         this.headbox.visible = false;
         this.savebutton.visible = true;
         SoundManager.playSound(click1);
      }
      
      private function onColourSliderChanged(param1:SliderEvent) : *
      {
         switch(param1.target.name)
         {
            case "headhue":
               this.editedAppearance.headHSL[0] = param1.value;
               break;
            case "headsaturation":
               this.editedAppearance.headHSL[1] = param1.value;
               break;
            case "headbrightness":
               this.editedAppearance.headHSL[2] = param1.value;
               break;
            case "bodyhue":
               this.editedAppearance.torsoHSL[0] = param1.value;
               break;
            case "bodysaturation":
               this.editedAppearance.torsoHSL[1] = param1.value;
               break;
            case "bodybrightness":
               this.editedAppearance.torsoHSL[2] = param1.value;
               break;
            case "legshue":
               this.editedAppearance.legsHSL[0] = param1.value;
               break;
            case "legssaturation":
               this.editedAppearance.legsHSL[1] = param1.value;
               break;
            case "legsbrightness":
               this.editedAppearance.legsHSL[2] = param1.value;
         }
         this.savebutton.visible = true;
         this.removeChampion();
         this.createChampionPreview();
      }
      
      private function createChampionPreview() : *
      {
         this.avatarGraphic = new ChampionGraphic(this.editedAppearance);
         this.avatarGraphic.scaleX = this.avatarGraphic.scaleY = 4;
         this.avatarGraphic.x = 243;
         this.avatarGraphic.y = 67;
         addChild(this.avatarGraphic);
         setChildIndex(this.headbox,this.numChildren - 1);
         this.headPreviewGraphic = new ChampionGraphic(this.headPreviewAppearance);
         this.headPreviewGraphic.scaleX = this.headPreviewGraphic.scaleY = 3;
         this.headPreviewGraphic.headOnly();
         this.headPreviewGraphic.x = 447;
         this.headPreviewGraphic.y = 110;
         addChild(this.headPreviewGraphic);
         this.headPreviewGraphic.mouseEnabled = false;
         setChildIndex(this.blockbox,this.numChildren - 1);
         setChildIndex(this.blockbutton,this.numChildren - 1);
      }
      
      private function removeChampion() : *
      {
         removeChild(this.avatarGraphic);
         this.avatarGraphic.destroy();
         this.avatarGraphic = null;
         removeChild(this.headPreviewGraphic);
         this.headPreviewGraphic.destroy();
         this.headPreviewGraphic = null;
      }
      
      private function closeHeadPicker(param1:MouseEvent) : *
      {
         this.headbox.visible = false;
      }
      
      private function openHeadPicker(param1:MouseEvent) : *
      {
         this.headbox.visible = true;
         SoundManager.playSound(click1);
      }
      
      private function onSaveClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new DataChangedEvent(DataChangedEvent.CHANGED,this.editedAppearance.toString(),true));
         this.savebutton.visible = false;
         SoundManager.playSound(click1);
      }
      
      private function blockOver(param1:MouseEvent) : *
      {
         this.blockbox.visible = true;
      }
      
      private function blockOut(param1:MouseEvent) : *
      {
         this.blockbox.visible = false;
      }
      
      private function openSitelockPage(param1:MouseEvent) : *
      {
         navigateToURL(new URLRequest("http://www.multiplayer.gg/gungame/track.php"),"_blank");
      }
      
      internal function __setProp_headhue_mainShop_CharacterWindow_Layer1_0() : *
      {
         try
         {
            this.headhue["componentInspectorSetting"] = true;
         }
         catch(e:Error)
         {
         }
         this.headhue.direction = "horizontal";
         this.headhue.enabled = true;
         this.headhue.liveDragging = true;
         this.headhue.maximum = 180;
         this.headhue.minimum = -180;
         this.headhue.snapInterval = 1;
         this.headhue.tickInterval = 0;
         this.headhue.value = 0;
         this.headhue.visible = true;
         try
         {
            this.headhue["componentInspectorSetting"] = false;
         }
         catch(e:Error)
         {
         }
      }
      
      internal function __setProp_headsaturation_mainShop_CharacterWindow_Layer1_0() : *
      {
         try
         {
            this.headsaturation["componentInspectorSetting"] = true;
         }
         catch(e:Error)
         {
         }
         this.headsaturation.direction = "horizontal";
         this.headsaturation.enabled = true;
         this.headsaturation.liveDragging = true;
         this.headsaturation.maximum = 40;
         this.headsaturation.minimum = -100;
         this.headsaturation.snapInterval = 1;
         this.headsaturation.tickInterval = 0;
         this.headsaturation.value = 0;
         this.headsaturation.visible = true;
         try
         {
            this.headsaturation["componentInspectorSetting"] = false;
         }
         catch(e:Error)
         {
         }
      }
      
      internal function __setProp_headbrightness_mainShop_CharacterWindow_Layer1_0() : *
      {
         try
         {
            this.headbrightness["componentInspectorSetting"] = true;
         }
         catch(e:Error)
         {
         }
         this.headbrightness.direction = "horizontal";
         this.headbrightness.enabled = true;
         this.headbrightness.liveDragging = true;
         this.headbrightness.maximum = 30;
         this.headbrightness.minimum = -100;
         this.headbrightness.snapInterval = 1;
         this.headbrightness.tickInterval = 0;
         this.headbrightness.value = 0;
         this.headbrightness.visible = true;
         try
         {
            this.headbrightness["componentInspectorSetting"] = false;
         }
         catch(e:Error)
         {
         }
      }
      
      internal function __setProp_bodyhue_mainShop_CharacterWindow_Layer1_0() : *
      {
         try
         {
            this.bodyhue["componentInspectorSetting"] = true;
         }
         catch(e:Error)
         {
         }
         this.bodyhue.direction = "horizontal";
         this.bodyhue.enabled = true;
         this.bodyhue.liveDragging = true;
         this.bodyhue.maximum = 180;
         this.bodyhue.minimum = -180;
         this.bodyhue.snapInterval = 1;
         this.bodyhue.tickInterval = 0;
         this.bodyhue.value = 0;
         this.bodyhue.visible = true;
         try
         {
            this.bodyhue["componentInspectorSetting"] = false;
         }
         catch(e:Error)
         {
         }
      }
      
      internal function __setProp_bodysaturation_mainShop_CharacterWindow_Layer1_0() : *
      {
         try
         {
            this.bodysaturation["componentInspectorSetting"] = true;
         }
         catch(e:Error)
         {
         }
         this.bodysaturation.direction = "horizontal";
         this.bodysaturation.enabled = true;
         this.bodysaturation.liveDragging = true;
         this.bodysaturation.maximum = 40;
         this.bodysaturation.minimum = -100;
         this.bodysaturation.snapInterval = 1;
         this.bodysaturation.tickInterval = 0;
         this.bodysaturation.value = 0;
         this.bodysaturation.visible = true;
         try
         {
            this.bodysaturation["componentInspectorSetting"] = false;
         }
         catch(e:Error)
         {
         }
      }
      
      internal function __setProp_bodybrightness_mainShop_CharacterWindow_Layer1_0() : *
      {
         try
         {
            this.bodybrightness["componentInspectorSetting"] = true;
         }
         catch(e:Error)
         {
         }
         this.bodybrightness.direction = "horizontal";
         this.bodybrightness.enabled = true;
         this.bodybrightness.liveDragging = true;
         this.bodybrightness.maximum = 30;
         this.bodybrightness.minimum = -100;
         this.bodybrightness.snapInterval = 1;
         this.bodybrightness.tickInterval = 0;
         this.bodybrightness.value = 0;
         this.bodybrightness.visible = true;
         try
         {
            this.bodybrightness["componentInspectorSetting"] = false;
         }
         catch(e:Error)
         {
         }
      }
      
      internal function __setProp_legshue_mainShop_CharacterWindow_Layer1_0() : *
      {
         try
         {
            this.legshue["componentInspectorSetting"] = true;
         }
         catch(e:Error)
         {
         }
         this.legshue.direction = "horizontal";
         this.legshue.enabled = true;
         this.legshue.liveDragging = true;
         this.legshue.maximum = 180;
         this.legshue.minimum = -180;
         this.legshue.snapInterval = 1;
         this.legshue.tickInterval = 0;
         this.legshue.value = 0;
         this.legshue.visible = true;
         try
         {
            this.legshue["componentInspectorSetting"] = false;
         }
         catch(e:Error)
         {
         }
      }
      
      internal function __setProp_legssaturation_mainShop_CharacterWindow_Layer1_0() : *
      {
         try
         {
            this.legssaturation["componentInspectorSetting"] = true;
         }
         catch(e:Error)
         {
         }
         this.legssaturation.direction = "horizontal";
         this.legssaturation.enabled = true;
         this.legssaturation.liveDragging = true;
         this.legssaturation.maximum = 40;
         this.legssaturation.minimum = -100;
         this.legssaturation.snapInterval = 1;
         this.legssaturation.tickInterval = 0;
         this.legssaturation.value = 0;
         this.legssaturation.visible = true;
         try
         {
            this.legssaturation["componentInspectorSetting"] = false;
         }
         catch(e:Error)
         {
         }
      }
      
      internal function __setProp_legsbrightness_mainShop_CharacterWindow_Layer1_0() : *
      {
         try
         {
            this.legsbrightness["componentInspectorSetting"] = true;
         }
         catch(e:Error)
         {
         }
         this.legsbrightness.direction = "horizontal";
         this.legsbrightness.enabled = true;
         this.legsbrightness.liveDragging = true;
         this.legsbrightness.maximum = 30;
         this.legsbrightness.minimum = -100;
         this.legsbrightness.snapInterval = 1;
         this.legsbrightness.tickInterval = 0;
         this.legsbrightness.value = 0;
         this.legsbrightness.visible = true;
         try
         {
            this.legsbrightness["componentInspectorSetting"] = false;
         }
         catch(e:Error)
         {
         }
      }
   }
}

