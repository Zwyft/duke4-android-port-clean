//=============================================================================
// HumanTrigger: 
// Used when you want both NPCs and Players but not all pawns to be able to 
// trigger something.
// 
//=============================================================================
class HumanTrigger extends Trigger;

DefaultProperties
{
     ClassProximityType=class'Engine.PlayerPawn'
     ClassProximityType2=class'dnAI.HumanNPC'
     TriggerType=TT_ClassProximity
}
