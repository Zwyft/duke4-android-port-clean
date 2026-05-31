//=============================================================================
// PuppetStretch.
//=============================================================================
class PuppetStretch extends PuppetWorker;

var(Puppet) name StretchBoneName;
var actor StretchEnd;
var(Puppet) name StretchEndTag;
var(Puppet) float StretchFactor;
var(Puppet) rotator StretchOrient;
var(Puppet) vector StretchMeshOffset;
var(Puppet) vector StretchWorldOffset;

DefaultProperties
{
	StretchBoneName=End
	StretchFactor=1.000000
}
