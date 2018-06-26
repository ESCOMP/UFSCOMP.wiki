This milestone includes configurations of the Community Mediator for Earth Prediction Systems (CMEPS) with active ocean and sea ice components, options for both active and data atmosphere components, and a data runoff component. All components are coupled through [National Unified Operational Prediction Capability (NUOPC)](https://www.earthsystemcog.org/projects/nuopc/) interfaces. Workflow is provided via the [Common Infrastructure for Modeling the Earth (CIME)](https://github.com/esmci/cime), which includes the data models and automated tools for downloading associated forcing files; a case control system to manage configuration, compilation, and execution; and a NUOPC-compliant Driver and Mediator. All associated CIME and model component repositories are managed in the [UFSCOMP](https://github.com/ESCOMP/UFSCOMP) umbrella repository. 


### Supported Platforms
This milestone has been tested successfully on these platforms:
- Cheyenne/NCAR
- Hobart/NCAR
- Theia/NOAA

### Supported Compsets
Component sets or *compsets* are a shorthand for known configurations of model components. This milestone release includes the compsets listed below.  More information about compsets and the compset naming convention is available in the [CIME documentation](http://esmci.github.io/cime/users_guide/compsets.html).

- **BMOM** (2000_CAM40_CLM45%SP_CICE_MOM6_SROF_SGLC_SWAV):  A fully coupled system with four active components: the Community Atmosphere Model (CAM) with version 4 physics, the Community Land Model (CLM) version 4.5, Los Alamos Sea Ice Model (CICE), and the Modular Ocean Model version 6 (MOM6).
- **CMOM** (2000_DATM%NYF_SLND_DICE%SSMI_MOM6_DROF%NYF_SGLC_SWAV): Active ocean (MOM6) forced by a data atmosphere with [Coordinated Ocean-ice Reference Experiments version 2 (COREv2)](http://data1.gfdl.noaa.gov/nomads/forms/core/COREv2.html) Normal Year Forcings (NYF). The data ice component reads sea ice extent from Special Sensor Microwave Imager (SSMI) climatological data and computes a surface flux which is sent to the Mediator. The data river provides climatological normal year forcings.
- **CMOM_IAF** (2000_DATM%IAF_SLND_DICE%IAF_MOM6_DROF%IAF_SGLC_SWAV): Same as CMOM compset, but uses the COREv2 Interannual Forcings (IAF) instead of Normal Year Forcings.
- **GMOM** (2000_DATM%NYF_SLND_CICE_MOM6_DROF%NYF_SGLC_SWAV): Active ocean (MOM6) and ice (CICE) components forced by a data atmosphere and data river with COREv2 Normal Year Forcings.
- **GMOM_IAF** (2000_DATM%IAF_SLND_CICE_MOM6_DROF%IAF_SGLC_SWAV): Same as GMOM, but forcings are COREv2 Interannual Forcings.
- **F2000Nuopc** (2000_CAM40_CLM50%SP_CICE%PRES_DOCN%DOM_SROF_SGLC_SWAV): Active atmosphere (CAM with version 4.0 physics), active land (CLM version 5.0), prescribed sea ice (CICE), and a data ocean model with prescribed climatological SST and ice-coverage.
- **I2000Clm50SpNuopc** (2000_DATM%GSWP3v1_CLM50%SP_SICE_SOCN_SROF_SGLC_SWAV):  Active land (CLM version 5.0) forced by a data atmosphere using Global Soil Wetness Project Phase 3 (GSWP3v1) forcings.
- **DTEST** (2000_DATM%NYF_SLND_CICE_DOCN%SOM_DROF%NYF_SGLC_SWAV_TEST): A compset with a data ocean in the slab ocean model mode (SOM), which computes a prognostic sea surface temperature and a freeze/melt potential (surface Q-flux) used by the sea ice model. This is used to test the ocean-ice interaction with the ice model in relative isolation and to test regridding in the Mediator.
- **X** (2000_XATM_XLND_XICE_XOCN_XROF_XGLC_XWAV): All dead components. This configuration used for testing data flow through the Mediator.
- **A** (2000_DATM%NYF_SLND_DICE%SSMI_DOCN%DOM_DROF%NYF_SGLC_SWAV): A compset with all data models. This is used to test the CIME infrastructure, especially when porting to new platforms.
- **ADWAV** (2000_SATM_SLND_SICE_SOCN_SROF_SGLC_DWAV%CLIMO): Data wave running in climatological mode. This is used to test the data wave "cap" and wave communication with the Mediator.


### Included Test Suite

A test suite is included with the milestone that automatically exercises all of the supported compsets and compares the output against previously generated baseline results on the supported platforms.  Each test follows a naming convention defined by CIME. The full explanation of the test naming convention is available in the [CIME documentation](http://esmci.github.io/cime/users_guide/testing.html). Here we give a brief summary of the parts of the test naming convention relevant to this milestone.  The general format for a test name is:

`TESTTYPE[_MODIFIERS].GRID.COMPSET[.MACHINE_COMPILER[.TESTMODS]]`

* All tests in this suite have **TESTTYPE** of `SMS`, which is a "smoke startup test."
* The **MODIFIERS** `_Vnuopc` and `_Vmct` refer to the use of the NUOPC/CMEPS infrastructure and the MCT infrastructure, respectively. The purpose of running both is to compare results of the NUOPC version against previously validated MCT versions.  The _L options indicate the run length, e.g. `_Ld5` is a five day run and `_Ln5` is a five timestep run.
* The **GRID** specification is of the form `f19_g16` where the `f19` indicates the atmosphere/land grid are on a 1.9x2.5 degree grid and the `g16` indicates the ocean/ice are on 1 degree displaced pole grid.  See the [CIME user's guide for more information about available grids](http://esmci.github.io/cime/users_guide/grids.html).
* **COMPSET** is one of the supported component set aliases listed above.
* **MACHINE_COMPILER** must be one of the supported combinations, i.e., `cheyenne_intel` or `theia_intel`.
* **TESTMODS** adds user-specific modifications to the test such as namelist modifications or custom shell commands. For example, the `allactive-nuopc_cap_io` option turns on the history output for active components.

|  Tests                    |
|------------------------------------|
|SMS_Vnuopc_Ld5.f19_g16.BMOM.cheyenne_intel.allactive-nuopc_cap_io |
|SMS_Vmct_Ld5.f19_g16.BMOM.cheyenne_intel.allactive-nuopc_cap_io   |
|SMS_Vmct_Ld5.T62_g16.CMOM.cheyenne_intel.mom-nuopc_cap            |
|SMS_Vnuopc_Ld5.T62_g16.CMOM.cheyenne_intel.mom-nuopc_cap          |
|SMS_Vnuopc_Ld5.T62_g16.GMOM.cheyenne_intel.mom-nuopc_cap          |
|SMS_Vmct_Ld5.T62_g16.GMOM.cheyenne_intel.mom-nuopc_cap            |
|SMS_Vnuopc_Ln5.T62_g37.DTEST.cheyenne_intel.cice-nuopc_cap        |
|SMS_Vmct_Ln5.T62_g37.DTEST.cheyenne_intel.cice-nuopc_cap          |
|SMS_Vnuopc_Ln5.f19_g16.F2000Nuopc.cheyenne_intel.cam-nuopc_cap    |
|SMS_Vmct_Ln5.f19_g16.F2000Nuopc.cheyenne_intel.cam-nuopc_cap      |
|SMS_Vnuopc.f19_g16.X.cheyenne_intel                               |
|SMS_Vmct.f19_g16.X.cheyenne_intel                                 |
|SMS_Vnuopc_Ld1.T31_g37_rx1.A.cheyenne_intel                       |
|SMS_Vmct_Ld1.T31_g37_rx1.A.cheyenne_intel                         |
|SMS_Vnuopc_Ld2.ww3a.ADWAV.cheyenne_intel                          |
|SMS_Vmct_Ld2.ww3a.ADWAV.cheyenne_intel                            |
|SMS_Vnuopc_Ln5.f45_f45_mg37.I2000Clm50SpNuopc.cheyenne_intel.clm-nuopc_cap |
|SMS_Vmct_Ln5.f45_f45_mg37.I2000Clm50SpNuopc.cheyenne_intel.clm-nuopc_cap   |
|SMS_Vnuopc_Ln5.ne16_ne16_mg17.QPC4.cheyenne_intel.cam-nuopc_cap            |
|SMS_Vmct_Ln5.ne16_ne16_mg17.QPC4.cheyenne_intel.cam-nuopc_cap              |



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