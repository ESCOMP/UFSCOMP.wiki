This milestone includes configurations of the Community Mediator for Earth Prediction Systems (CMEPS) with active ocean and sea ice components, options for both active and data atmosphere components, and a data runoff component. All components are coupled through [National Unified Operational Prediction Capability (NUOPC)](https://www.earthsystemcog.org/projects/nuopc/) interfaces. Workflow is provided via the [Common Infrastructure for Modeling the Earth (CIME)](https://github.com/esmci/cime), which includes the data models and automated tools for downloading associated forcing files; a case control system to manage configuration, compilation, and execution; and a NUOPC-compliant Driver and Mediator. All associated CIME and model component repositories are managed in the [UFSCOMP](https://github.com/ESCOMP/UFSCOMP) umbrella repository. 


### Supported Platforms
This milestone has been tested successfully on these platforms:
- Cheyenne/NCAR
- Hobart/NCAR
- Theia/NOAA

### Supported Compsets
Two validated compsets are included with this milestone:
- _2000_DATM%NYF_SLND_CICE_MOM6_DROF%NYF_SGLC_SWAV_:  [Coordinated Ocean-ice Reference Experiments version 2 (COREv2)](http://data1.gfdl.noaa.gov/nomads/forms/core/COREv2.html) Normal Year Forcings are provide via a data atmosphere model and used to force active sea ice (Los Alamos CICE) and ocean components (Modular Ocean Model version 6, MOM6). COREv2 river runoff forcings are provided via a data runoff component.
- _2000_CAM40_CLM45%SP_CICE_MOM6_SROF_SGLC_SWAV_:  A fully coupled system with four active components: the Community Atmosphere Model (CAM) with version 4 physics, the Community Land Model version 4.5 (CLM), Los Alamos CICE, and MOM6.

### Initial Conditions
MOM6 is started at rest and uses initial temperature and salinity conditions from the [World Ocean Atlas 2005 (WOA2005) dataset](https://www.nodc.noaa.gov/OC5/WOA05/pr_woa05.html).  These and other required input files are available on the supported platforms.  In addition, if this milestone is ported to another platform, the CIME case control system will automatically retrieve input data from the CESM input data subversion repository.

### Run Sequence
The application uses the following run sequence.
```
runSeq::
      @1800   #ocean coupling step
	  MED med_phases_prep_ocn
	  MED med_connectors_prep_med2ocn
	  MED -> OCN :remapMethod=redist
	  OCN
	  @1800   # atmosphere coupling step
            MED med_phases_prep_ice
            MED med_connectors_prep_med2ice
            MED -> ICE :remapMethod=redist
            MED med_phases_prep_rof
            MED med_connectors_prep_med2rof
            MED -> ROF :remapMethod=redist
            ICE
            ROF
            ROF -> MED :remapMethod=redist
            MED med_connectors_post_rof2med
            ICE -> MED :remapMethod=redist
            MED med_connectors_post_ice2med
            MED med_fraction_set
	    MED med_phases_atmocn_flux
	    MED med_phases_atmocn_ocnalb
            MED med_phases_prep_atm
            MED med_connectors_prep_med2atm
            MED -> ATM :remapMethod=redist
            ATM
            ATM -> MED :remapMethod=redist
            MED med_connectors_post_atm2med
            MED med_phases_accum_fast
	  @
  	  OCN -> MED :remapMethod=redist
	  MED med_connectors_post_ocn2med
      @
::
```

### Coupling Fields 
The application passes a limited set of coupling fields between MOM6 and the Mediator.

**Mediator to MOM6**

|  Standard Name                    |   Units    |
|-----------------------------------|------------|
| water_evaporation_flux            | kg m-2 s-1 |
| downwelling_longwave_flux         | W m-2      |
| surface_net_upward_longwave_flux  | W m-2      |
| rainfall_flux                     | kg m-2 s-1 |
| surface_upward_sensible_heat_flux | W m-2      |
| surface_downward_diffuse_shortwave_flux_due_to_near_infrared_radiation | W m-2 |
| surface_downward_diffuse_shortwave_flux_due_to_visible_radiation       | W m-2 |
| surface_downward_direct_shortwave_flux_due_to_near_infrared_radiation  | W m-2 |
| surface_downward_direct_shortwave_flux_due_to_visible_radiation        | W m-2 |
| surface_snow_melt_flux            | kg m-2 s-1 | 
| surface_downward_eastward_stress  | N m-2      |
| surface_downward_northward_stress | N m-2      |


**MOM6 to Mediator**

|  Standard Name              |   Units   |
|-----------------------------|-----------|
| sea_surface_mask            | 1         |
| surface_temperature         | K         |
| sea_surface_salinity        | g kg-1    |
| eastward_sea_water_velocity | m s-1     |
| northward_sea_water_velocity| m s-1     |

## Validation

## Discussion and Limitations

### Mediator updates

### Cap updates

### Limitations

## Download, Build and Run

```
# Clone UFSCOMP
$ git clone https://github.com/ESCOMP/UFSCOMP.git
$ cd UFSCOMP
$ git checkout cmeps_v0.1

# Check out externals including MOM6 and CIME
$ ./manage_externals/checkout_externals

# Set environment
$ export CIME_MODEL=cesm
$ export PROJECT=<your project>   # account to charge for run

# Create new case and build
$ cd cime/scripts
$ ./create_newcase --case testmom_nuopc --compset 2000_DATM%NYF_SLND_DICE%SSMI_MOM6_DROF%NYF_SGLC_SWAV --res T62_g16 --run-unsupported --driver nuopc --walltime 00:30
# NOTE: On Theia, walltime should be 01:00

$ cd testmom_nuopc
$ ./xmlchange --id DOUT_S --val FALSE  # turn off short term archiving
$ ./xmlchange --id INFO_DBUG --val 2   # turn on debug output
$ ./case.setup
$ ./case.build

# Submit the run
# On Theia only:
$ ./xmlchange --id JOB_QUEUE --val batch    # debug queue limited to 30 min

$ ./case.submit

$ ./xmlquery RUNDIR   # Output will be in RUNDIR
```