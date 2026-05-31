//=============================================================================
// MusicTrigger.
//=============================================================================
class MusicTrigger extends Triggers;

var() string TrackName;
var() bool   LoopMusic;
var() bool   Instant;
var() float  CrossfadeSeconds;
var() bool   OnceOnly;
var() bool   Push; 
var() bool   ShowTrigger;

replication
{
reliable if(Role == Role_Authority)
	TrackName, Instant, Push, OnceOnly;
}

function Trigger( actor Other, pawn EventInstigator )
{
	if(ShowTrigger)
	{
		BroadcastMessage("MusicTrigger: TrackName: "$TrackName$" Instant:"$Instant$" CrossfadeSeconds:"$CrossfadeSeconds);
	}

	MusicPlay(TrackName,LoopMusic,Instant,CrossfadeSeconds,Push);
	if(OnceOnly)
	{
		SetCollision(false,false,false);
		disable('Trigger');
	}	
}

DefaultProperties
{
	ShowTrigger=false
	LoopMusic=True
}
