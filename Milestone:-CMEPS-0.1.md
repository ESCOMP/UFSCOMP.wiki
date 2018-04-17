## Description

In this milestone the Modular Ocean Model 6 (MOM6) was coupled to a data atmosphere (datm), data ice (dice) and data runoff (drof) models using the Community Mediator for Earth Prediction Systems (CMEPS). A goal of the milestone was to use versions of MOM6 and its National Unified Operational Prediction Capability (NUOPC) cap that are as close as possible to the version used for coupling MOM6 within the NOAA Environmental Modeling System (NEMS). CMEPS was based on the NEMS mediator, and shares with it a similar explicit coupling approach.

MOM6 is running with a global 1 degree grid (gx1). The data atmosphere model is part of the [Common Infrastructure for Modeling the Earth (CIME)](https://github.com/esmci/cime) toolset. In addition, the CIME case control system and workflow are used for running this coupled system. This milestone begins a process of generalizing the MOM6 cap and CMEPS so that they can be shared between the CESM project and the NEMS-based system at the National Weather Service.

The following fields are coupled in this prototype:  

**Mediator to MOM6**

| Coupled Field                |  Standard Name    |   Units   |
| -----------------------------|-------------------|-----------|
| wind stress (2 components)   |                   |           |
| sensible heat flux           |                   |           |
| evaporation                  |                   |           |
| longwave up heat flux        |                   |           |
| longwave down heat flux      |                   |           |
| shortwave down (4 components)|                   |           |
| rain                         |                   |           |
| snow                         |                   |           | 


**MOM6 to Mediator**

| Coupled Field                |  Standard Name    |   Units   |
| -----------------------------|-------------------|-----------|
| ocean mask                   |                   |           |
| sea surface temperature      |                   |           |
| sea surface salinity         |                   |           |
| surface velocity (2 comps)   |                   |           |

In CMEPS, the atmosphere/ocean fluxes are computed in the Mediator in the `med_phases_atmocn_flux` method and then passed to the atmosphere and ocean models.


## Discussion and Limitations

### Initial components

At the start, two versions of the MOM6 model were available in different coupled configurations and an early version of CMEPS.  Specifically, this included:

* *A version of MOM6 coupled in NEMS with a NUOPC cap* - This model runs coupled with an atmosphere and ice model through the NEMS mediator.
* *An initial version of the Community Earth System Model 2 (CESM2) with MOM6 using the Model Coupling Toolkit (MCT) coupling infrastructure* - The MOM6 MCT cap is fairly unique in this implementation and leverages some custom modifications to the top level MOM6 code.
* *An early version of CESM2 based on the CMEPS coupling infrastructure* - This infrastructure does not fully validate against the MCT version yet.  So far it has been used to couple data, dead, and a limited number of active models together, but never a prognostic ocean model.

After some prototyping, it was decided to try to create an initial demonstration of  a coupled datm-dice-drof-MOM6 model leveraging the CMEPS coupling infrastructure in CESM2, the MOM6 model version from the CESM2 coupled MCT configuration (without using the customized top level MOM6 code), and the MOM6 NUOPC cap from NEMS.  The goal was to demonstrate the ability to couple MOM6 to CMEPS using the NEMS NUOPC cap as much as possible.  It would also provide a first step in understanding the mediator and cap differences between the CESM2 and NEMS approaches. 

### Mediator updates
CMEPS uses `ESMF_Mesh` as the internal grid representation while the MOM6 cap advertises its fields using the `ESMF_Grid` data type.  To address this, a new capability was added into CMEPS that converts a transferred `ESMF_Grid` into an `ESMF_Mesh`.  This is now a basic feature supported in CMEPS.

Additionally, the the atmosphere-ocean flux calculation was verified in the mediator and a new `prep_ocn` mediator method was introduced to generate merged and computed fields to pass to the ocean.

### Cap updates
The MOM6 cap required modifications to support coupling with CMEPS. The following modification were made to the NEMS MOM6 NUOPC cap:

* The CMEPS shared coupled field infrastructure was used to build the internal field list and to advertise and realize the coupling fields in the cap.  This approach will not be used long term as it introduces a dependency on CMEPS shared functions, which may not be needed or available in all coupled systems.
* Memory for the coupling fields in ESMF import and export States was allocated explicitly *without* pointers to MOM6 allocated memory.  This was done because (1) the coupling fields provided and required in MOM6 do not match up one-to-one with the coupling fields in CMEPS, and (2) some fields require transformations (such as vector rotation and sign change) and those transformations should not be applied directly to fields inside MOM6 internal memory.
* Import and export methods were introduced to copy data from/to ESMF import/export States to the ice_ocean_boundary datatype in MOM6.  Field indexing in MOM6 is complex and the cleanest way to index fields needs to be explored further.
* A `DataInitialization` method was added to support more complex initialization sequencing in CESM2.  The `DataInitialize` method was not fully validated and coupled fields were ignored for the first 2 coupling periods of the run.
* A MOM6 method was used to allocate memory in the `ice_ocean_boundary` datatype.  
* Support for vector rotation was turned off as the implementation was problematic.
* Four downward shortwave fields were introduced in the CMEPS coupling field list for MOM6.  In CESM2, normally just the net shortwave is passed.
