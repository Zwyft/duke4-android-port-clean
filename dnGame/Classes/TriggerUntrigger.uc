//=============================================================================
// TriggerUntrigger.
//=============================================================================
class TriggerUntrigger extends Triggers;

function Trigger(Actor Other, Pawn EventInstigator)
{
	GlobalUntrigger( Event, Instigator );
}

DefaultProperties
{
    Texture=Texture'Engine.S_TrigTriggerUntrigger'
}
