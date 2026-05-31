class InfChainFuel extends ChainsawFuel;

function bool UseAmmo(int AmountNeeded)
{
	return true;
}

simulated function int GetModeAmount(int Mode)
{
	return ModeAmount[0];
}

function SetModeAmount(int Mode, int Amount)
{
}

simulated function int GetModeAmmo()
{
	return ModeAmount[0];
}

function SetModeAmmo(int Amount)
{
}

simulated function NextAmmoMode()
{
	AmmoMode++;
	if (AmmoMode >= MaxAmmoMode)
		AmmoMode = 0;
}

DefaultProperties
{
}
