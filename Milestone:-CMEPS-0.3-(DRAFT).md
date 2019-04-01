This milestone is a release of the Community Mediator for Earth Prediction Systems (CMEPS) with the ability to reproduce the same behavior as the existing Mediator in the NOAA Environment Modeling System (NEMS) used in the [Unified Forecast System (UFS)](https://www.weather.gov/sti/stimodeling_nggps_implementation).   The release includes a compset configuration of the UFS Subseasonal-to-Seasonal coupled application with the Finite Volume Cubed Sphere - Global Forecast System atmosphere (FV3GFS), the Modular Ocean Model (MOM6) and the Los Alamos Sea Ice Model (CICE5). The workflow is provided by the [Common Infrastructure for Modeling the Earth (CIME)](http://esmci.github.io/cime/). 

The purpose of this milestone is to demonstrate that the CMEPS Mediator is capable of reproducing the same behavior as the existing NEMS Mediator and can therefore replace the NEMS Mediator. This milestone is validated by running the same configuration as the UFS Subseasonal-to-Seasonal coupled system but using the CMEPS Mediator in place of the NEMS Mediator. The system is validated by comparing four 35-day CMEPS runs against a set of recent benchmarks conducted with UFS.

CMEPS and CIME were extended to support existing behaviors used in the UFS Subseasonal-to-Seasonal system to reduce any differences between the systems.  UFS uses a special sequential cold start run sequence to generate an initial set of fluxes. The system is then restarted with only the Mediator reading in the initial fluxes and the atmosphere, ocean, and ice components reading in their initial conditions. This behavior is reproduced using CMEPS.  See the FAQ for [specific instructions](#how-do-i-generate-an-initial-set-of-fluxes-for-the-mediator) on how to generate an initial set of fluxes and restart only the Mediator.

The NEMS Mediator is not currently fully conservative: a special nearest neighbor fill is used along the coastline to ensure physically realistic values are available in cells where masking mismatches would otherwise leave unmapped values.  Although CMEPS has a conservative option and support for fractional surface types, the NEMS nearest neighbor fills were implemented in CMEPS so that the two Mediators would have similar behavior. In a future release, the fully conservative option will be enabled.

## Supported Compsets
A _compset_ is a specific configuration of components in a coupled system including a set of grid resolutions.  The following compsets are supported in this milestone. 

* UFS_S2S (FVGFS-MOM6-CICE5): Fully active configuration of coupled atmosphere, ocean and ice components. Supported resolutions:
    * C96_t061 (atmosphere: C96 cubed sphere, ocean/ice: 2/3 degree tripolar)
    * C96_t025 (atmosphere: C96 cubed sphere, ocean/ice: 1/4 degree tripolar)
    * C384_t025 (atmosphere: C384 cubed sphere, ocean/ice: 1/4 degree tripolar)

## Supported Platforms
This milestone has been tested on the following platforms:
* Theia/NOAA
* Cheyenne/NCAR
* Stampede2/XSEDE

## Limitations and Known Bugs
This milestone release has the following limitations:
1. The codebases used for the CICE model differs between the NEMS runs and the CMEPS runs. Both systems are using a version of CICE5, but the codebases are not identical. Every effort was made to make the ice namelist parameters as close as possible between the two systems.  A formal analysis of the code differences has not been completed.
2. The FV3GFS repository is not publicly available so a local git repository is provided on each supported platform.
3. MOM6 and FV3 must be run on separate sets of processors due to an interaction with FMS when both are called on the same processors. This is the default configuration and is preferable anyway because it allows for concurrency in the system.

## Download, Build and Run

```
# Clone UFSCOMP umbrella repository
$ git clone https://github.com/ESCOMP/UFSCOMP.git
$ cd UFSCOMP
$ git checkout app_fv3gfs-cmeps

# Check out all model components and CIME
# IMPORTANT: Use the appropriate Externals files for your platform

# Cheyenne:
$ ./manage_externals/checkout_externals

# Stampede2:
$ ./manage_externals/checkout_externals -e Externals.Stampede2.cfg

# Theia:  
$ ./manage_externals/checkout_externals -e Externals.Theia.cfg

# Create UFS S2S case using the name "ufs.s2s" (the user can choose any name)
$ cd cime/scripts
$ ./create_newcase --compset UFS_S2S --res C384_t025 --case ufs.s2s.c384_t025 --driver nuopc --run-unsupported

# Setup and Build
$ cd ufs.s2s  # this is your "case root" directory
$ ./case.setup
$ ./case.build

# Turn off short term archiving
$ ./xmlchange DOUT_S=FALSE

# Submit a 1 hour cold start run to generate mediator restart
$ ./xmlchange STOP_OPTION=nhours
$ ./xmlchange STOP_N=1
$ ./case.submit

# Output appears in the case run directory:
# On Cheyenne:
$ cd /glade/scratch/<user>/ufs.s2s

# On Stampede2:
$ cd $SCRATCH/ufs.s2s

# On Theia:
$ cd /scratch4/NCEPDEV/nems/noscrub/<user>/cimecases/ufs.s2s
```

## FAQ

### How do I change the model resolutions?

The **--res** flag is used to create a case with different horizontal resolution. For example, following commands modify horizontal resolution of the underlying model components for **UFS_S2S** compset:
```
# FV3 is in C96 (1.0­ degree) and MOM (and CICE) is in 0.25­ degree resolution
./create_newcase --compset UFS_S2S --res C96_t025 --case ufs.s2s.c96_t025 --driver nuopc --run-unsupported

# FV3 is in C384 (0.25­ degree) and MOM (and CICE) is in 0.25­ degree resolution
./create_newcase --compset UFS_S2S --res C384_t025 --case ufs.s2s.c384_t025 --driver nuopc --run-unsupported
```

### How do I change the PE layout?

Changing default PE layout allows to run modeling system more efficiently and adapt it for different applications such as high-resolution cases.
 
The following command shows the default PE layout of the case:
```
cd /path/to/UFSCOMP/cime/script/ufs.s2s.c384_t025
./pelayout
```

To change the default PE layout **temporarily**, xmlchange command is used. For example, following commands are used to assign custom PE layout for c384_t025 case:
```
cd /path/to/UFSCOMP/cime/script/ufs.s2s.c384_t025
./xmlchange NTASKS_CPL=312
./xmlchange NTASKS_ATM=312
./xmlchange NTASKS_OCN=360
./xmlchange NTASKS_ICE=24
./xmlchange ROOTPE_OCN=312
./xmlchange ROOTPE_ICE=672
```
This will assign 312 cores to ATM and CPL, 360 cores to OCN and 24 cores to ICE components. In this setup, all the model components run concurrently and PEs will be distributed as 0-311 for ATM and CPL, 312-671 for OCN and 672-696 for ICE components.

To change the default PE layout **permanently** for specific case:
```
# Goto main configuration file used to define PE layout
cd /path/to/UFSCOMP/components/fv3/cime_config/config_pes.xml
# And find specific case and edit ntasks and rootpe elements in the XML file.
# For example, a%C384.+oi%tx0.25v1 is used to modify default PE layout for c384_t025 case. 
```

### How do I adjust the wallclock time for the job submitted to the batch system?

For a new case, pass the --walltime parameter to create_newcase.  For example, to default the job time to 20 minutes, you would use this command:
```
$ ./create_newcase --compset UFS_S2S --res C384_t025 --case ufs.s2s.c384_t025.tw --driver nuopc --run-unsupported --walltime=00:20:00
```
For an existing case, you can change the job walltime time using xmlchange inside the case directory:
```
$ ./xmlchange JOB_WALLCLOCK_TIME=00:20:00
```


### How do I restart the coupled system?

To restart the model, re-submit a case after a previous run by setting **CONTINUE_RUN** XML option to **TRUE**

```
$ cd /path/to/UFSCOMP/cime/script/ufs.s2s  # back to your case root
$ ./xmlchange CONTINUE_RUN=TRUE
$ ./xmlchange STOP_OPTION=ndays
$ ./xmlchange STOP_N=1
$ ./case.submit
```

In this case, the modeling system will use the warm start run sequence which allows concurrency. 

### How do I generate an initial set of fluxes for the Mediator?

To run the system concurrently, an initial set of fluxes must be available to the Mediator. This capability was implemented to match the existing protocol used in the UFS. The basic procedure is to (1) run a cold start run sequence for one hour so the Mediator can write out a restart file, and then (2) run the system again with the Mediator set read this restart file (containing fluxes for the first timestep) while the other components read in their original initial conditions.  The detailed steps are as follows:

1. Run the model for 1 hour to produce a Mediator restart file.

```
./create_newcase --compset UFS_S2S --res C384_t025 --case ufs.s2s.c384_t025.bench.2012040100 --driver nuopc --run-unsupported
cd ufs.s2s.c384_t025.bench.2012040100
./case.setup
./case.build
./xmlchange DOUT_S=FALSE
./xmlchange STOP_N=1
./xmlchange STOP_OPTION=nhours
./case.submit
```

2. Restart the coupled system with only the Mediator reading in a restart file.
```
./xmlchange MEDIATOR_READ_RESTART=TRUE
./xmlchange STOP_OPTION=ndays
./xmlchange STOP_N=1
./case.submit
```

Just as with the **CONTINUE_RUN** option, the modeling system will also use the warm start run sequence when MEDIATOR_READ_RESTART is set as TRUE so that the model component will run concurrently.

### How do I change the initial conditions?

The input file directories are set in the XML file _/path/to/UFSCOMP/cime/config/cesm/machines/config_machines.xml_. Note that this file is divided into sections based on machine.  This file sets the following three environment variables:

* **UGCSINPUTPATH**: directory containing initial conditions
* **UGCSFIXEDFILEPATH**: fixed files for FV3 such as topography, land-sea mask and land use types for different model resolutions 
* **UGCSADDONPATH**: fixed files for mediator such as grid spec file for desired FV3 model resolution  

The relevent entiries for each directory can be found under special XML element called as **machine**. For exmaple, **\<machine MACH="cheyenne">** element points to machine dependent entries for Cheyenne.

The default directories for Cheyenne, Stampede2 and Theia are as follows:

```
Cheyenne:
<env name="UGCSINPUTPATH">/glade/work/turuncu/FV3GFS/benchmark-inputs/2012010100/gfs/fcst</env>
<env name="UGCSFIXEDFILEPATH">/glade/work/turuncu/FV3GFS/fix_am</env>
<env name="UGCSADDONPATH">/glade/work/turuncu/FV3GFS/addon</env>

Stampede2:
<env name="UGCSINPUTPATH">/work/06242/tg855414/stampede2/FV3GFS/benchmark-inputs/2012010100/gfs/fcst</env>
<env name="UGCSFIXEDFILEPATH">/work/06242/tg855414/stampede2/FV3GFS/fix_am</env>
<env name="UGCSADDONPATH">/work/06242/tg855414/stampede2/FV3GFS/addon</env>

Theia:
<env name="UGCSINPUTPATH">/scratch4/NCEPDEV/nems/noscrub/Rocky.Dunlap/INPUTDATA/benchmark-inputs/2012010100/gfs/fcst</env>
<env name="UGCSFIXEDFILEPATH">/scratch4/NCEPDEV/nems/noscrub/Rocky.Dunlap/INPUTDATA/fix_am</env>
<env name="UGCSADDONPATH">/scratch4/NCEPDEV/nems/noscrub/Rocky.Dunlap/INPUTDATA/addon</env>
```

There are four different initial conditions for the C384 / 1/4 degree resolution available with this release, each based on CFS analyses: 2012-01-01, 2012-04-01, 2012-07-01 and 2012-10-01.  

There are several steps to modify the initial condition of the coupled system:
1. Update the UGCSINPUTPATH variable to point to the desired directory containing the initial conditions
2. Update the ice namelist to point to the correct initial condition file
3. Modify the start date of the simulation

There are two ways to update the UGCSINPUTPATH variable: 
* Make the change in _/path/to/UFSCOMP/cime/config/cesm/machines/config_machines.xml_.  This will set the default path used for all new cases created *after* the change.
* In an existing case, make the change in _env_machine_specific.xml_ in the case root directory.  This will only affect this single case.

The ice component needs to be manually updated to point to the correct initial condition file. To update initial conditions for the ice component, modify the _user_nl_cice_ file in the case root and set ice_ic to the full path of the ice initial condition. For example, the initial condition for date 2012010100 should be provided as follows:

```
Cheyenne:
ice_ic = "/glade/work/turuncu/FV3GFS/benchmark-inputs/2012010100/gfs/fcst/cice5_model.res_2012010100.nc"

Stampede2:
ice_ic = "/work/06242/tg855414/stampede2/FV3GFS/benchmark-inputs/2012010100/gfs/fcst/cice5_model.res_2012010100.nc"

Theia:
ice_ic = "/scratch4/NCEPDEV/nems/noscrub/Rocky.Dunlap/INPUTDATA/benchmark-inputs/2012010100/gfs/fcst/cice5_model.res_2012010100.nc"
```

Finally, the start date of the simulation needs to be updated to the date of the new initial condition. This is done using _xmlchange_ in your case root directory. For example:
```
./xmlchange RUN_REFDATE=2012-01-01
./xmlchange RUN_STARTDATE=2012-01-01
```

### How do I compile/run in debug mode?
Running in debug mode will enable compiler checks and turn on additional diagnostic output include the ESMF PET logs (one for each MPI task).  Running in debug mode is recommended if you run into an issue or plan to make any code changes.

In your case directory:
```
$ ./xmlchange DEBUG=TRUE
$ ./case.build --clean-all
$ ./case.build
```

### Where do I see the timing profile of a run?

After a run completes, the timing information is copied into the `timing` directory under your case root. The timing summary file has the name `cesm_timing.CASE-NAME.XXX.YYY`. Detailed timing of individual parts of the system is available in the `cesm.ESMF_Profile.summary.XXX.YYY` file.

## Validation

The purpose of the validation is to show that components used in the UFS Subseasonal-to-Seasonal system (FV3GFS, MOM6, and CICE5) coupled through the CMEPS Mediator shows similar physical results as the three components coupled through the NEMS Mediator. This shows that the CMEPS Mediator is reproducing the same physical coupling, field exchanges, and grid interpolation as the NEMS Mediator. A series of benchmarks were recently run using the UFS Subseasonal-to-Seasonal application over a 7 year period using the NEMS Mediator. These NEMS benchmarks were compared against the operational CFS and showed similar skill to that system. For this validation, the CMEPS-based system was used to perform four 35-day runs from four of the same CFS-based initial conditions as used in the NEMS benchmark: January, April, July, and October 2012. Sea surface temperature and ice extent were analyzed for the runs.