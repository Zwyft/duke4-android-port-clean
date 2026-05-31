//=============================================================================
// EDFRPG
// Created by: Futuretime23
// Created on: 8/5/2022
//
// Changelog;
//		10/25/2022 - Added file
//=============================================================================
class EDFRPG extends EDFGrunts;

#exec OBJ LOAD FILE=..\Meshes\c_characters.dmx

DefaultProperties
{
     EgoKillValue=8
     Mesh=DukeMesh'c_characters.EDF2'
     WeaponInfo(0)=(WeaponClass="dnGame.RPG",PrimaryAmmoCount=500,altAmmoCount=50)
     Health=50
     BaseEyeHeight=27.000000
     EyeHeight=27.000000
     GroundSpeed=420.000000
     bIsHuman=True
     CollisionRadius=17.000000
     CollisionHeight=39.000000
     bAggressiveToPlayer=true
     bVisiblySnatched=false
     bRandomFace=false
}
