//=============================================================================
// dnSwitchDecoration
// Edited by: Krispy
// Edited on: 3/10/2023
//
// Changelog:
//	   3/10/2023  - Added Hand_SlapButton for dnSwitchDecoration interation
//=============================================================================
class dnSwitchDecoration extends dnDecoration;

struct SwitchState
{
	var () bool  AfterSequence;
	var () name  Sequence;
	var () bool  SequenceLoop;
	var () sound Sound;
	var () name  Event;
	var () sound AmbientSound;
	var () class<actor> SpawnActor;
	var () Mesh 	Mesh;
	var () Texture 	Skin;	
};

var() SwitchState SwitchStates[8];
var() bool RandomState;	// Randomly select a state whenever triggered
var() bool Loop;		// Loop after last state.
var() int CurrentSwitchState;
var() int NumberStates;
var   bool bTriggeredOnce;

var() name BrokenEvent;
var() bool bBroken;
var() actor	GlobalOther;

function PostBeginPlay()
{
	local SwitchInpatcher IP;

	PlayAnim(SwitchStates[CurrentSwitchState].Sequence,1.0,0.0);

	IP = spawn( class'SwitchInpatcher' );
	IP.Tags[0] = BrokenEvent;
	IP.MySwitch = Self;
	IP.Inpatch();

	Super.PostBeginPlay();
}

// Bring Duke His Gun
function BringGunUp()
{
	DukePlayer( GlobalOther ).Hand_WeaponUp();
}

function Used( Actor Other, Pawn EventInstigator )
{
	local Actor HitActor;

	if ( EventInstigator == none )
		return;
		
	// FairFriend: Can't use touchscreen if carrying an object
	if ( Other.IsA( 'DukePlayer' ) && !( DukePlayer( Other ).CarriedDecoration == None ) )
		return;

	//CloseTime = 0.0;
	
	HitActor = EventInstigator.TraceFromCrosshair( EventInstigator.UseDistance );
	if ( HitActor == Self )
	{
		SetCollision( false, false, false );
		bProjTarget = false;

		HitActor   = EventInstigator.TraceFromCrosshair( EventInstigator.UseDistance );
		if ( ( HitActor != None) )
		{
			if ( Other.IsA( 'DukePlayer' ) )
				DukePlayer( Other ).Hand_SlapButton();
		}

		Super.Used (Other, EventInstigator);
		bProjTarget = true;
		SetCollision( true, true, true );
		GlobalOther = Other;
		SetCallbackTimer(0.5,false,'BringGunUp');

	}
}

function Broken( actor Other, pawn EventInstigator )
{
	if ( Other != Self )
		bBroken = true;
}

event GlobalTrigger( name TriggerEvent, optional Pawn Instigator, optional actor Other )
{
	if ( bBroken )
		return;
	else
		Super.GlobalTrigger( TriggerEvent, Instigator, Other );
}

function AnimEnd()
{
	if (bTriggeredOnce)
		if((CurrentSwitchState>=0)&&(CurrentSwitchState<NumberStates))
			if(SwitchStates[CurrentSwitchState].AfterSequence)
			{
				if(SwitchStates[CurrentSwitchState].Sound!=none)
					PlaySound(SwitchStates[CurrentSwitchState].Sound);	
		
				if(SwitchStates[CurrentSwitchState].Event!='')
					GlobalTrigger(SwitchStates[CurrentSwitchState].Event,Instigator);	
	
				AmbientSound=SwitchStates[CurrentSwitchState].AmbientSound;
			
				if(SwitchStates[CurrentSwitchState].SpawnActor!=none)
					Spawn(SwitchStates[CurrentSwitchState].SpawnActor);
					
				if(SwitchStates[CurrentSwitchState].Mesh!=none)
					Mesh=SwitchStates[CurrentSwitchState].Mesh;

				if(SwitchStates[CurrentSwitchState].Skin!=none)
					Skin=SwitchStates[CurrentSwitchState].Skin;
				enable('Trigger');
			}
}

function Trigger( actor Other, pawn EventInstigator )
{
	disable('Trigger');
	bTriggeredOnce = True;

	Instigator=EventInstigator;
	super.Trigger(Other,EventInstigator);	// Process standard decoration code

	// Have I finished playing all states?
	if(CurrentSwitchState>=NumberStates)
		return;

	if(RandomState) 
		currentSwitchState=Rand(NumberStates);
	else
	{
		CurrentSwitchState++;
		if(Loop)									// Should I loop?
			if(CurrentSwitchState>=NumberStates)	// Have I exceeded my maximum # of states?
				CurrentSwitchState=0;				// Start at the very beginning.
	}
	
	// Fire off the current switch state:
	if(SwitchStates[CurrentSwitchState].Sequence!='')
	{
		if(SwitchStates[CurrentSwitchState].SequenceLoop)
			LoopAnim(SwitchStates[CurrentSwitchState].Sequence,1.0,0.0);
		else
			PlayAnim(SwitchStates[CurrentSwitchState].Sequence,1.0,0.0);
	}
	if(!SwitchStates[currentSwitchState].AfterSequence)
	{
		if(SwitchStates[CurrentSwitchState].Sound!=none)
			PlaySound(SwitchStates[CurrentSwitchState].Sound);	
	
		if(SwitchStates[CurrentSwitchState].Event!='')
			GlobalTrigger(SwitchStates[CurrentSwitchState].Event,EventInstigator);	
	
		AmbientSound=SwitchStates[CurrentSwitchState].AmbientSound;
		
		if(SwitchStates[CurrentSwitchState].SpawnActor!=none)
			Spawn(SwitchStates[CurrentSwitchState].SpawnActor);

		if(SwitchStates[CurrentSwitchState].Mesh!=none)
			Mesh=SwitchStates[CurrentSwitchState].Mesh;

		if(SwitchStates[CurrentSwitchState].Skin!=none)
			Skin=SwitchStates[CurrentSwitchState].Skin;
		enable('Trigger');
	}
	
}

DefaultProperties
{
}
