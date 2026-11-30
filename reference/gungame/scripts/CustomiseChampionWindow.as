// Readable reference copy - original obfuscated name: §_-kj§
package
{
   import events.DataChangedEvent;
   import fl.controls.Slider;
   import fl.events.SliderEvent;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1953")]
   public class CustomiseChampionWindow extends MovieClip
   {
      
      public var headbrightness:Slider;
      
      public var legsbrightness:Slider;
      
      public var bodysaturation:Slider;
      
      public var closeXButton:MenuButton;
      
      public var headsaturation:Slider;
      
      public var customiseSaveButton:MenuButton;
      
      public var bodybrightness:Slider;
      
      public var headhue:Slider;
      
      public var bodyhue:Slider;
      
      public var closeWindowButton:MenuButton;
      
      public var legshue:Slider;
      
      public var headprev:MenuButton;
      
      public var legssaturation:Slider;
      
      public var blockbutton:MenuButton;
      
      public var blockbox:MovieClip;
      
      public var headnext:MenuButton;
      
      private var avatarGraphic:ChampionGraphic;
      
      private var customisedAppearance:ChampionGraphicData;
      
      public function CustomiseChampionWindow(param1:ChampionGraphicData)
      {
         super();
         this.customisedAppearance = new ChampionGraphicData();
         this.customisedAppearance.fromString(param1.toString());
         this.createChampionPreview();
         addEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
         this.closeXButton.addEventListener(MouseEvent.CLICK,this.onCloseXClicked);
         this.closeWindowButton.addEventListener(MouseEvent.CLICK,this.onCloseXClicked);
         this.customiseSaveButton.addEventListener(MouseEvent.CLICK,this.onCustomiseSaveClicked);
         this.headhue.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.headsaturation.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.headbrightness.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.bodyhue.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.bodysaturation.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.bodybrightness.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.legshue.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.legssaturation.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.legsbrightness.addEventListener(SliderEvent.CHANGE,this.onColourSliderChanged);
         this.headnext.addEventListener(MouseEvent.CLICK,this.headChanged);
         this.headprev.addEventListener(MouseEvent.CLICK,this.headChanged);
         setChildIndex(this.blockbox,this.numChildren - 1);
         setChildIndex(this.blockbutton,this.numChildren - 1);
         if(GunGameMain.domain != "www.multiplayer.gg")
         {
            this.addEventListener(MouseEvent.MOUSE_OVER,this.blockOver);
            this.addEventListener(MouseEvent.MOUSE_OUT,this.blockOut);
            this.blockbutton.addEventListener(MouseEvent.CLICK,this.openSitelockPage);
         }
         this.blockbox.visible = false;
         this.blockbutton.visible = false;
         this.__setProp_headhue_customiseChampionWindow_Layer1_0();
         this.__setProp_headsaturation_customiseChampionWindow_Layer1_0();
         this.__setProp_headbrightness_customiseChampionWindow_Layer1_0();
         this.__setProp_bodyhue_customiseChampionWindow_Layer1_0();
         this.__setProp_bodysaturation_customiseChampionWindow_Layer1_0();
         this.__setProp_bodybrightness_customiseChampionWindow_Layer1_0();
         this.__setProp_legshue_customiseChampionWindow_Layer1_0();
         this.__setProp_legssaturation_customiseChampionWindow_Layer1_0();
         this.__setProp_legsbrightness_customiseChampionWindow_Layer1_0();
      }
      
      private function handleEnterFrame(param1:Event) : *
      {
         removeEventListener(Event.ENTER_FRAME,this.handleEnterFrame);
         this.headhue.value = this.customisedAppearance.headHSL[0];
         this.headsaturation.value = this.customisedAppearance.headHSL[1];
         this.headbrightness.value = this.customisedAppearance.headHSL[2];
         this.bodyhue.value = this.customisedAppearance.torsoHSL[0];
         this.bodysaturation.value = this.customisedAppearance.torsoHSL[1];
         this.bodybrightness.value = this.customisedAppearance.torsoHSL[2];
         this.legshue.value = this.customisedAppearance.legsHSL[0];
         this.legssaturation.value = this.customisedAppearance.legsHSL[1];
         this.legsbrightness.value = this.customisedAppearance.legsHSL[2];
      }
      
      private function blockOver(param1:MouseEvent) : *
      {
         this.blockbox.visible = true;
         this.blockbutton.visible = true;
      }
      
      private function blockOut(param1:MouseEvent) : *
      {
         this.blockbox.visible = false;
         this.blockbutton.visible = false;
      }
      
      private function headChanged(param1:MouseEvent) : *
      {
         if(param1.target.name == "headprev")
         {
            if(--this.customisedAppearance.headID < 0)
            {
               this.customisedAppearance.headID = 2;
            }
         }
         else if(++this.customisedAppearance.headID > 2)
         {
            this.customisedAppearance.headID = 0;
         }
         this.removeChampion();
         this.createChampionPreview();
      }
      
      private function createChampionPreview() : *
      {
         this.avatarGraphic = new ChampionGraphic(this.customisedAppearance);
         var _temp_1:* = this.avatarGraphic;
         this.avatarGraphic.scaleY = 3;
         _temp_1.scaleX = 3;
         this.avatarGraphic.x = 140;
         this.avatarGraphic.y = -30;
         addChild(this.avatarGraphic);
      }
      
      private function removeChampion() : *
      {
         removeChild(this.avatarGraphic);
         this.avatarGraphic.destroy();
         this.avatarGraphic = null;
      }
      
      private function onColourSliderChanged(param1:SliderEvent) : *
      {
         switch(param1.target.name)
         {
            case "headhue":
               this.customisedAppearance.headHSL[0] = param1.value;
               break;
            case "headsaturation":
               this.customisedAppearance.headHSL[1] = param1.value;
               break;
            case "headbrightness":
               this.customisedAppearance.headHSL[2] = param1.value;
               break;
            case "bodyhue":
               this.customisedAppearance.torsoHSL[0] = param1.value;
               break;
            case "bodysaturation":
               this.customisedAppearance.torsoHSL[1] = param1.value;
               break;
            case "bodybrightness":
               this.customisedAppearance.torsoHSL[2] = param1.value;
               break;
            case "legshue":
               this.customisedAppearance.legsHSL[0] = param1.value;
               break;
            case "legssaturation":
               this.customisedAppearance.legsHSL[1] = param1.value;
               break;
            case "legsbrightness":
               this.customisedAppearance.legsHSL[2] = param1.value;
         }
         this.removeChampion();
         this.createChampionPreview();
      }
      
      private function openSitelockPage(param1:MouseEvent) : *
      {
         navigateToURL(new URLRequest("http://www.multiplayer.gg/gungame/track.php"),"_blank");
      }
      
      private function onCloseXClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("closeClicked"));
      }
      
      private function onCustomiseSaveClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new DataChangedEvent(DataChangedEvent.CHANGED,this.customisedAppearance.toString()));
      }
      
      public function destroy() : *
      {
         this.customisedAppearance = null;
         this.avatarGraphic.destroy();
      }
      
      internal function __setProp_headhue_customiseChampionWindow_Layer1_0() : *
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
      
      internal function __setProp_headsaturation_customiseChampionWindow_Layer1_0() : *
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
      
      internal function __setProp_headbrightness_customiseChampionWindow_Layer1_0() : *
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
      
      internal function __setProp_bodyhue_customiseChampionWindow_Layer1_0() : *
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
      
      internal function __setProp_bodysaturation_customiseChampionWindow_Layer1_0() : *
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
      
      internal function __setProp_bodybrightness_customiseChampionWindow_Layer1_0() : *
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
      
      internal function __setProp_legshue_customiseChampionWindow_Layer1_0() : *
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
      
      internal function __setProp_legssaturation_customiseChampionWindow_Layer1_0() : *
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
      
      internal function __setProp_legsbrightness_customiseChampionWindow_Layer1_0() : *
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

