//=============================================================================
// dnPawnFreeze_Bellowsaur
// Created by: Futuretime23
// Created on: 10/22/2022
//
// WHAT KILLED THE DINOSAURS? THE ICE AGE!!!
//
// Changelog:
//	   10/25/2022 - Added file
//=============================================================================
class dnPawnFreeze_Bellowsaur extends ActorFreeze;

var class<Actor>	BodyBlockClass;
var Actor			BodyBlock;
var class<Actor>	LeftArmBlockClass, RightArmBlockClass;
var Actor			LeftArmBlock, RightArmBlock;
var class<Actor>	LegsBlockClass;
var Actor			LegsBlock;



function AttachEffect( Actor Other )
{
	local MeshInstance minst;
	local int i;
		
	Super.AttachEffect( Other );

	// Attach body effect.
	BodyBlock = spawn( BodyBlockClass, Self,, Location );
	BodyBlock.AttachActorToParent( Owner );
	BodyBlock.Drawscale = 2;

	LeftArmBlock = spawn( LeftArmBlockClass, Self,, Location );
	LeftArmBlock.AttachActorToParent( Owner );
	LeftArmBlock.Drawscale = 2;

	RightArmBlock = spawn( RightArmBlockClass, Self,, Location );
	RightArmBlock.AttachActorToParent( Owner );
	RightArmBlock.Drawscale = 2;

	LegsBlock = spawn( LegsBlockClass, Self,, Location );
	LegsBlock.AttachActorToParent( Owner );
	LegsBlock.MountOrigin.Z -= 10;
	LegsBlock.Drawscale = 2;
	
	if ( Other.IsA('Pawn') )
		Pawn(Other).FreezePawn();
		
	if ( Other.IsA('AIPawn') )
		Pawn(Other).FreezeAIPawn();
		
	PlaySound(Sound'dnGame.dnPawnFreeze.FRFreeze', SLOT_Talk, 15.0);
} 


DefaultProperties
{
	BodyBlockClass=class'FrozenBlockBody'
	LeftArmBlockClass=class'FrozenBlockLeftArm'
	RightArmBlockClass=class'FrozenBlockRightArm'
	LegsBlockClass=class'FrozenBlockLegs'
}