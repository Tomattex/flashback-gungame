// Readable reference copy - original obfuscated name: §_-dP§
package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.utils.Timer;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol2138")]
   public class TeamSelectWindow extends MovieClip
   {
      
      public var blueCross:MovieClip;
      
      public var bluebutton:MenuButton;
      
      public var redCross:MovieClip;
      
      public var redbutton:MenuButton;
      
      public var blueteamcounttext:TextField;
      
      public var redTeamCountText:TextField;
      
      private var _timer:Timer;
      
      private var teamPlayerCounts:Array;
      
      private var canJoinBlue:Boolean = false;
      
      private var canJoinRed:Boolean = false;
      
      public function TeamSelectWindow()
      {
         super();
         this._timer = new Timer(500);
         this._timer.addEventListener(TimerEvent.TIMER,this.onTimerTick);
         this._timer.start();
         this.teamPlayerCounts = [0,0,0];
         this.bluebutton.addEventListener(MouseEvent.MOUSE_OVER,this.onTeamButtonOver);
         this.redbutton.addEventListener(MouseEvent.MOUSE_OVER,this.onTeamButtonOver);
         this.bluebutton.addEventListener(MouseEvent.MOUSE_OUT,this.onTeamButtonOut);
         this.redbutton.addEventListener(MouseEvent.MOUSE_OUT,this.onTeamButtonOut);
         this.bluebutton.addEventListener(MouseEvent.CLICK,this.onTeamChoiceClicked);
         this.redbutton.addEventListener(MouseEvent.CLICK,this.onTeamChoiceClicked);
         this.onTimerTick();
         this.tabChildren = false;
      }
      
      private function onTeamButtonOver(param1:MouseEvent) : *
      {
         if(param1.target.name == "bluebutton" && !this.canJoinBlue)
         {
            this.blueCross.visible = true;
         }
         else if(param1.target.name == "redbutton" && !this.canJoinRed)
         {
            this.redCross.visible = true;
         }
      }
      
      private function onTeamButtonOut(param1:MouseEvent) : *
      {
         if(param1.target.name == "bluebutton")
         {
            this.blueCross.visible = false;
         }
         else if(param1.target.name == "redbutton")
         {
            this.redCross.visible = false;
         }
      }
      
      private function onTeamChoiceClicked(param1:MouseEvent) : *
      {
         if(param1.target.name == "bluebutton" && this.canJoinBlue)
         {
            dispatchEvent(new Event("bluePicked"));
         }
         else if(param1.target.name == "redbutton" && this.canJoinRed)
         {
            dispatchEvent(new Event("redPicked"));
         }
      }
      
      private function countTeamPlayers() : *
      {
         this.teamPlayerCounts = [0,0,0];
         var _loc1_:* = 0;
         while(_loc1_ < GameSession.players.length)
         {
            if(GameSession.players[_loc1_])
            {
               ++this.teamPlayerCounts[GameSession.players[_loc1_].team];
            }
            _loc1_++;
         }
         this.canJoinBlue = true;
         this.canJoinRed = true;
         if(this.teamPlayerCounts[1] > this.teamPlayerCounts[2])
         {
            this.canJoinBlue = false;
         }
         if(this.teamPlayerCounts[2] > this.teamPlayerCounts[1])
         {
            this.canJoinRed = false;
         }
      }
      
      private function updateTeamSelectDisplay() : *
      {
         this.blueteamcounttext.text = String(this.teamPlayerCounts[1]) + " players";
         this.redTeamCountText.text = String(this.teamPlayerCounts[2]) + " players";
         this.blueCross.visible = false;
         this.redCross.visible = false;
         if(mouseX > this.bluebutton.x - 80 / 2 && mouseX < this.bluebutton.x + 80 / 2 && mouseY > this.bluebutton.y - 100 / 2 && mouseY < this.bluebutton.y + 100 / 2)
         {
            if(!this.canJoinBlue)
            {
               this.blueCross.visible = true;
            }
         }
         if(mouseX > this.redbutton.x - 80 / 2 && mouseX < this.redbutton.x + 80 / 2 && mouseY > this.redbutton.y - 100 / 2 && mouseY < this.redbutton.y + 100 / 2)
         {
            if(!this.canJoinRed)
            {
               this.redCross.visible = true;
            }
         }
      }
      
      private function onTimerTick(param1:Event = null) : *
      {
         this.countTeamPlayers();
         this.updateTeamSelectDisplay();
      }
      
      public function destroy() : *
      {
         this._timer.removeEventListener(TimerEvent.TIMER,this.onTimerTick);
         this._timer.stop();
         this._timer = null;
      }
   }
}

