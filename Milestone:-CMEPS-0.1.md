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

In CMEPS, the atmosphere/ocean fluxes are computed in the Mediator in the `med_phases_atmocn_flux` method and then passed to the atmosphere and ocean models for use.


## Discussion and Limitations

An effort to introduce a version of MOM6 with a NUOPC cap to couple into CMEPS was undertaken over the last couple months.  Several versions of the MOM6 model were available as a starting point,

A version of MOM6 coupled in NEMS with a NUOPC cap existed.  This model ran coupled with an atmosphere and ice model through the NEMS mediator.
An initial version of the Community Earth System Model 2 (CESM2) with MOM6 using the Model Coupling Toolkit (MCT) coupler and MCT coupling infrastructure existed within the CESM project.  The MOM6 MCT cap is fairly unique in this implementation and leverages some custom modifications to the top level MOM6 code.
An early version of CESM2 based on the CMEPS coupling infrastructure was available.  This infrastructure does not fully validate against the MCT version yet.  So far it has been used to couple data, dead, and a limited number of active models together, but never a prognostic ocean model.

After some prototyping, it was decided to try to create an initial demonstration of  a coupled datm-dice-drof-MOM6 model leveraging the CMEPS coupling infrastructure in CESM2, the MOM6 model version from the CESM2 coupled MCT configuration but not using the customized top level MOM6 code, and the MOM6 NUOPC cap from NEMS.  The goal was to demonstrate the ability to couple MOM6 to CMEPS using the NEMS NUOPC cap as much as possible.  It would also provide a first step in understanding the mediator and cap differences between the CESM2 and NEMS approaches. 

There were a number of challenges in developing the system.  First, the CMEPS mediator operates with ESMF_Mesh datatypes as the grid representation internally while MOM6 advertises its grid on the ESMF_Grid datatype.  Some work was done to support the transfer of grids to the CMEPS mediator with conversion of the grid to mesh internally within CMEPS.  The initialization and connectors were validated for this step and this is now a basic feature supported in CMEPS.

Another hurdle that had to be cleared was getting the CMEPS mediator implementation updated to the point where reasonable coupling fields could be passed to a prognostic ocean model.  Finally, the MOM6 cap needed some modifications to support coupling with CMEPS.

As currently implemented, the following modification were made to the NEMS MOM6 NUOPC cap to be used with CMEPS,

the CMEPS "shared" coupled field lists and infrastructure were used to build a fldList datatype and to advertise and realize the coupling fields in the cap.
memory for the coupling fields in ESMF import and export States was allocated explicitly WITHOUT pointers to MOM6 memory.  This was done for several reasons
the coupling fields provided and required in MOM6 do not match up 1:1 with the coupling fields in CMEPS.  It is probably a bad idea to mix pointers and non-pointer memory in the ESMF States as this may introduce some confusion.
several coupling fields need to be transformed, such as having rotations done or signs changed.  In the MOM6 NEMS cap, this is done "in memory" with the pointers.  This introduces confusion because the import and export fields and the internal memory are then defined in  fundamentally different ways yet they use the same memory locations.
import and export methods were introduced to copy data from/to ESMF import/export States to the ice_ocean_boundary datatype in MOM6.  Indexing in MOM6 is complex and the "proper" way to index needs to be explored further.
a dataInitialization method was added to support more complex initialization sequencing in CESM2.  The datainitialize method was not fully validated and coupled fields were ignored for the first 2 coupling periods of the run.
a MOM6 method was used to allocate memory in the ice_ocean_boundary datatype.  This could be used in NEMS as well.
support for vector rotation was turned off as the implementation was problematic.
four downward shortwave fields were introduced in the CMEPS coupling field list for MOM6.  In CESM2, normally just the net shortwave is passed.
