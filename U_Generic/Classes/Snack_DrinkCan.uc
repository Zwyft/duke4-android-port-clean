/*--------------------------------------------
Snack_DrinkCan

Created By: LiquidOtacon    5/4/2023

--------------------------------------------*/

class Snack_DrinkCan extends VendSnack;

#exec OBJ LOAD FILE=..\Meshes\c_generic.dmx
#exec OBJ LOAD FILE=..\Textures\hud_effects.dtx

DefaultProperties
{
     
     //VendTitle(0)=Texture'ezvend.descriptions.sportd_desc0'
     //VendTitle(1)=Texture'ezvend.descriptions.sportd_desc1'
     //VendTitle(2)=Texture'ezvend.descriptions.sportd_desc2'
     //VendTitle(3)=Texture'ezvend.descriptions.sportd_desc3'
     //VendIcon=SmackerTexture'SMK6.spdrink_spn'
     HealingAmount=5
     PickupIcon=Texture'hud_effects.ingame_hud.am_sportsdrink'
     VendPrice=BUCKS_5
     PickupViewMesh=DukeMesh'c_generic.can1'
     Mesh=DukeMesh'c_generic.can1'
     ItemName="Canned Drink"
     CollisionRadius=5.000000
     CollisionHeight=4.000000
	bDrink=true
}