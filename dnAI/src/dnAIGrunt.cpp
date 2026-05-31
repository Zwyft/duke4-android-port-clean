/*=============================================================================
	dnAIGrunt.cpp
=============================================================================*/
#include <Engine.h>
#include "dnAIClasses.h"

IMPLEMENT_CLASS(AGrunt);

void AGrunt::EstablishCoverN(void)
{
	//Get our level information and how many actors are in it.
	ULevel* CurrentLevel = GetLevel();
	INT MaxActors = CurrentLevel->Actors.Num();
	FLOAT CoverRadius = 64; //64 units by default

	// For each radiusactors class coverpoint
	for (int i = 0; i < MaxActors; i++)
	{
		AActor* TestActor = CurrentLevel->Actors(i);
		if (TestActor != nullptr && TestActor->IsA(ACoverSpot::StaticClass()))
		{
			if (TestActor->Location.SizeSquared() < Square(CoverRadius + TestActor->CollisionRadius))
			{
				// This is now our cover point.
					CurrentCoverSpot = (ACoverSpot*)TestActor;
					CurrentCoverSpot->bOccupied = true;
			}
		}
	}

}

void AGrunt::execEstablishCoverN(FFrame& Stack, RESULT_DECL)
{
	P_FINISH;
	//We call the CPPText defined function here now. Actual code is located in this function
	EstablishCoverN();
}




