// Readable reference copy - original obfuscated name: §_-fx§
package
{
   import flash.display.MovieClip;
   import flash.display.SimpleButton;
   import flash.events.Event;
   import flash.events.MouseEvent;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1078")]
   public class MainShopWindow extends MovieClip
   {
      
      public var backbutton:SimpleButton;
      
      public var characterWindow:CharacterWindow;
      
      public var charactertab:SimpleButton;
      
      public var weaponstab:SimpleButton;
      
      public var bgPanel:MovieClip;
      
      public var jetpackstab:SimpleButton;
      
      public var weaponswindow:UnlockShopPanel;
      
      public var jetpackswindow:UnlockShopPanel;
      
      public function MainShopWindow()
      {
         super();
         this.charactertab.addEventListener(MouseEvent.CLICK,this.onTabClicked);
         this.weaponstab.addEventListener(MouseEvent.CLICK,this.onTabClicked);
         this.jetpackstab.addEventListener(MouseEvent.CLICK,this.onTabClicked);
         this.backbutton.addEventListener(MouseEvent.CLICK,this.backClicked);
         this.weaponswindow = new UnlockShopPanel("weapons");
         this.jetpackswindow = new UnlockShopPanel("jetpacks");
         this.weaponswindow.x = this.jetpackswindow.x = 137;
         this.weaponswindow.y = this.jetpackswindow.y = 96;
         addChild(this.weaponswindow);
         addChild(this.jetpackswindow);
         this.showCharacterTab();
      }
      
      private function onTabClicked(param1:MouseEvent) : *
      {
         if(param1.target.name == "charactertab")
         {
            this.showCharacterTab();
         }
         else if(param1.target.name == "weaponstab")
         {
            this.showWeaponsTab();
         }
         else if(param1.target.name == "jetpackstab")
         {
            this.showJetpacksTab();
         }
         SoundManager.playSound(click1);
      }
      
      private function showCharacterTab() : *
      {
         this.characterWindow.visible = true;
         this.weaponswindow.visible = false;
         this.jetpackswindow.visible = false;
      }
      
      private function showWeaponsTab() : *
      {
         this.weaponswindow.visible = true;
         this.characterWindow.visible = false;
         this.jetpackswindow.visible = false;
         this.weaponswindow.refreshAfterBuy();
      }
      
      private function showJetpacksTab() : *
      {
         this.jetpackswindow.visible = true;
         this.weaponswindow.visible = false;
         this.characterWindow.visible = false;
         this.jetpackswindow.refreshAfterBuy();
      }
      
      private function backClicked(param1:MouseEvent) : *
      {
         dispatchEvent(new Event("backClicked"));
         SoundManager.playSound(click1);
      }
   }
}

