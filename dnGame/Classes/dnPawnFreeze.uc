//=============================================================================
// dnPawnFreeze
// Created by: Brandon Reinhart
// Edited by: Futuretime23
// Edited on: 10/22/2022
//
// Changelog:
//	   10/25/2022 - Added Weapon sound. AttachEffect() made simulated, added FreezePawn effect
//=============================================================================
class dnPawnFreeze extends ActorFreeze;

var class<Actor>	BodyBlockClass;
var Actor			BodyBlock;
var class<Actor>	LeftArmBlockClass, RightArmBlockClass;
var Actor			LeftArmBlock, RightArmBlock;
var class<Actor>	LegsBlockClass;
var Actor			LegsBlock;
var Actor 			OwnerReference;

#exec OBJ LOAD FILE=..\Sounds\dnsWeapn.dfx



simulated function RemoveEffect()
{
 Pawn(Owner).Shattered();
 BodyBlock.Destroy();
 LeftArmBlock.Destroy();
 RightArmBlock.Destroy();
 LegsBlock.Destroy();
}

simulated function AttachEffect( Actor Other )
{
	local MeshInstance minst;
	local int i;
		
	Super.AttachEffect( Other );

	// Attach body effect.
	BodyBlock = spawn( BodyBlockClass, Self,, Location );
	BodyBlock.AttachActorToParent( Owner );

	LeftArmBlock = spawn( LeftArmBlockClass, Self,, Location );
	LeftArmBlock.AttachActorToParent( Owner );

	RightArmBlock = spawn( RightArmBlockClass, Self,, Location );
	RightArmBlock.AttachActorToParent( Owner );

	LegsBlock = spawn( LegsBlockClass, Self,, Location );
	LegsBlock.AttachActorToParent( Owner );
	LegsBlock.MountOrigin.Z -= 10;
	
	if ( Other.IsA( 'Pawn' ) )
		Pawn( Other ).FreezePawn();
		
	if ( Other.IsA( 'AIPawn' ) )
		Pawn( Other ).FreezeAIPawn();
		
	PlaySound( Sound'dnsWeapn.Freezer.FRFreeze', SLOT_Talk, 15.0 );
} 



DefaultProperties
{
	BodyBlockClass=class'FrozenBlockBody'
	LeftArmBlockClass=class'FrozenBlockLeftArm'
	RightArmBlockClass=class'FrozenBlockRightArm'
	LegsBlockClass=class'FrozenBlockLegs'
}