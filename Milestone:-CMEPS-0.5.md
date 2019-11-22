## Overview

In this milestone, the Community Mediator for Earth Prediction Systems ([CMEPS](https://github.com/ESCOMP/CMEPS)) is used to couple the model components in NOAA's [Unified Forecast System (UFS)](https://www.weather.gov/sti/stimodeling_nggps_implementation) Subseasonal-to-Seasonal (S2S) application. The model components included are the Global Forecast System (GFS) atmosphere with the Finite Volume Cubed Sphere (FV3) dynamical core ([FV3GFS](https://vlab.ncep.noaa.gov/web/fv3gfs)), the Modular Ocean Model ([MOM6](https://www.gfdl.noaa.gov/mom-ocean-model/)) and the Los Alamos sea ice model ([CICE5](https://buildmedia.readthedocs.org/media/pdf/cesmcice/latest/cesmcice.pdf)). The purpose of this release was to introduce usability improvements to the [CMEPS 0.3 release](https://github.com/ESCOMP/UFSCOMP/wiki/Milestone:-CMEPS-0.3).

CMEPS leverages the Earth System Modeling Framework ([ESMF](https://www.earthsystemcog.org/projects/esmf/)) infrastructure, which consists of tools for building and coupling component models, along with the National Unified Operational Capability [(NUOPC) Layer](https://www.earthsystemcog.org/projects/nuopc/), a set of templates and conventions that increases interoperability in ESMF-based systems. The workflow used is the Common Infrastructure for Modeling the Earth ([CIME](http://esmci.github.io/cime/)) community workflow software. 

This is not an official release of the UFS S2S application, but a prototype system being used to evaluate specific aspects of CMEPS and the CIME workflow.

Changes relative to [CMEPS 0.3](https://github.com/ESCOMP/UFSCOMP/wiki/Milestone:-CMEPS-0.3) are:

* (Code change) The FV3GFS namelist is now properly handled by CIME, with support for changing PET layout and write component tasks. Several PET layout configurations have been verified to run on the supported platforms.
* (Diagnostics added) An initial performance [timing table](https://github.com/ESCOMP/UFSCOMP/wiki/Timing-Tables) was created including sample timings on NCAR's Cheyenne and TACC's Stampede2 using different PET layouts.

## Component Versions

This milestone uses the same versions of model components as CMEPS 0.3, but has an updated mediator code. The specified tags for the components are as follows: 

   * **UFSCOMP**: cmeps\_v0.5.1
   
     * **CMEPS**: cmeps\_v0.4.2 (new version of mediator but to create numerically stable modeling system and to be consistent with 0.3 release, _flux\_convergence=0_ and _flux\_max\_iteration=2_ are used)
     * **CIME**: cmeps_v0.4.4 (updated to fix Stampede2 file permission issue)
     * **FV3GFS CIME interface**: cmeps\_v0.4.3 (h2o_phys is set as .false. to be consistent with 0.3 release)
     * **FV3GFS**: cmeps\_v0.3
     * **MOM CIME interface**: cmeps_v0.4
     * **MOM**: cmeps\_v0.3
     * **CICE**: cmeps\_v0.3.1 (just includes modifications to work with newer version of mediator 0.4)

## Grids

The FV3GFS atmosphere is discretized on a _cubed sphere_ grid. This grid is based on a decomposition of the sphere into six identical regions, obtained by projecting the sides of a circumscribed cube onto a spherical surface. [See more information about the cubed sphere grid here](https://www.gfdl.noaa.gov/fv3/fv3-grids/). The cubed sphere grid resolution for this milestone is C384.

The MOM6 ocean and CICE5 sea ice components are discretized on a _tripolar_ grid. This type of grid avoids a singularity at the North Pole by relocating poles to the land masses of northern Canada and northern Russia, in addition to one at the South Pole. [See more information about _tripolar_ grids here](https://data1.gfdl.noaa.gov/CM2.X/oceangrid.html). The _tripolar_ grid resolution for this milestone is 1/4 degree.

## Run Sequences

In ESMF, component model execution is split into initialize, run, and finalize methods, and each method can have multiple phases. The run sequence specifies the order in which model component phases are called by a driver.  

To complete a run, a sequential _cold start_ run sequence generates an initial set of surface fluxes using a minimum set of files. The system is then restarted using a _warm start_ run sequence, with CMEPS reading in the initial fluxes and the atmosphere, ocean, and ice components reading in their initial conditions. 

### Cold Start Sequence

The cold start sequence initializes all model components using only a few files. The cold start sequence only needs to run for an hour. However, it is also possible to have longer initial run to restart the model.

The cold start run sequence below shows an outer (slow) loop and an inner (fast) loop each associated with a coupling interval. Normally the inner loop is faster, but for this milestone both loops were set to the same coupling interval, 1800 seconds. In general, the outer loop coupling interval must be a multiple of the inner loop interval.

An arrow ( ->) indicates that data is being transferred from one component to another during that step. CMEPS is shown as MED, FV3GFS as ATM, CICE5 as ICE, and MOM6 as OCN. Where a component name (e.g. ATM) or a component name and specific phase appears in the run sequence (e.g., MED med_phases_prep_atm), that is where in the sequence the component method or phase is run.

```
runSeq::                                
@1800                
   @1800             
     MED med_phases_prep_atm            
     MED -> ATM :remapMethod=redist     
     ATM                                
     ATM -> MED :remapMethod=redist     
     MED med_phases_prep_ice            
     MED -> ICE :remapMethod=redist     
     ICE                                
     ICE -> MED :remapMethod=redist     
     MED med_fraction_set               
     MED med_phases_prep_ocn_map        
     MED med_phases_aofluxes_run        
     MED med_phases_prep_ocn_merge      
     MED med_phases_prep_ocn_accum_fast 
     MED med_phases_history_write       
     MED med_phases_profile             
   @                                    
   MED med_phases_prep_ocn_accum_avg    
   MED -> OCN :remapMethod=redist       
   OCN                                  
   OCN -> MED :remapMethod=redist       
   MED med_phases_restart_write         
@                                       
::
``` 
### Warm Start Sequence

The warm start sequence, shown below, is for the main time integration loop. It is initialized by restart files generated by the cold start sequence. For this milestone the inner and outer coupling intervals are both set to 1800 seconds.  

```
@1800                
   MED med_phases_prep_ocn_accum_avg    
   MED -> OCN :remapMethod=redist       
   OCN                                  
   @1800             
     MED med_phases_prep_atm            
     MED med_phases_prep_ice            
     MED -> ATM :remapMethod=redist     
     MED -> ICE :remapMethod=redist     
     ATM                                
     ICE                                
     ATM -> MED :remapMethod=redist     
     ICE -> MED :remapMethod=redist     
     MED med_fraction_set               
     MED med_phases_prep_ocn_map        
     MED med_phases_aofluxes_run        
     MED med_phases_prep_ocn_merge      
     MED med_phases_prep_ocn_accum_fast 
     MED med_phases_history_write       
     MED med_phases_profile             
   @                                    
   OCN -> MED :remapMethod=redist       
   MED med_phases_restart_write         
@                                       
:: 
```

## Limitations and Known Bugs

* The NEMS (NOAA Environmental Modeling System) Mediator is not currently fully conservative when remapping surface fluxes between model grids: a special nearest neighbor fill is used along the coastline to ensure physically realistic values are available in cells where masking mismatches would otherwise leave unmapped values. Although CMEPS has a conservative option and support for fractional surface types, the NEMS nearest neighbor fills were implemented in CMEPS so that the two Mediators would have similar behavior. In a future release, the fully conservative option will be enabled.

* The current version of CIME case control system does not support the _JULIAN_ calendar type and the default calendar is set to _NOLEAP_ for this milestone. In addition, there are inconsistencies among the model components and mediator in terms of the calendar type and this might by observed by checking the [NetCDF](https://www.unidata.ucar.edu/software/netcdf/) time attributes of the model outputs. In a future release of the CMEPS modeling system, the _JULIAN_ calendar will be set as the default by ensuring the consistency of calendar type among the model components and mediator.

* The namelist options in ESMF config files with uppercase characters are not handled properly by the current version of the CIME case control system and _xmlchange_ can not change the value of those particular namelist options. This will be fixed in future release of the CMEPS modeling system.

* The results of the current modeling system on three platforms (Cheyenne/NCAR, Stampede2/XSEDE and Theia/NOAA) are shown in the following table. 

| Initial Conditions     | **Cheyenne**   | **Theia**    | **Stampede2**                                                     |
|---------|:--------------:|:------------:|:-----------------------------------------------------------------:|
| **Jan 2012** | Ran 35 days    | Ran 29 days\*  | Ran 35 days                                                |
| **Apr 2012** | Ran 35 days    | Ran 29 days\*  | Ran 35 days                                                |
| **Jul 2012** | Ran 35 days    | Ran 24 days\*  | Ran 35 days                                                |
| **Oct 2012** | Ran 35 days    | Ran 24 days\*  | Ran 35 days                                                |

**\* timed out at 8 hours due to the job scheduler limit**                                                          

## Supported Platforms

* Cheyenne/NCAR
* Stampede2/XSEDE
* Theia/NOAA


## Download, Build and Run

Currently, the UFSCOMP, [CMEPS](https://github.com/ESCOMP/CMEPS.git), [CIME](https://github.com/ESMCI/cime.git) and model components [MOM6](https://github.com/NCAR/MOM6.git) and [CICE](https://github.com/mvertens/CESM_CICE5.git) are distributed using public repositories but [FV3GFS](https://github.com/uturuncoglu/FV3) is a private repository on GitHub that requires additional steps to access. The first step is getting a GitHub account if you do not have one, by going to github.com and clicking Sign Up in the upper right. Once you have a GitHub account, please send a mail [here](mailto:turuncu@ucar.edu) to get permission to access the FV3GFS repository.

**To download, run and build:**

To clone UFSCOMP umbrella repository and checkout its components,

```
$ git clone https://github.com/ESCOMP/UFSCOMP.git
$ cd UFSCOMP
# To checkout the tag for this milestone:
$ git checkout cmeps_v0.5.1

# Check out all model components and CIME
# Note that there is no need to use separate Externals.cfg file for Stampede2 and Theia anymore
# Also, note that the manage externals asks username and password four times just for FV3GFS repository because it queries information from the private repository
$ ./manage_externals/checkout_externals
```

| Screenshot for checking out code and the UFSCOMP directory structure |
|:-:|
| <img src="images/cmeps_v0.4/screen_shot_download_build_run_a.png"> | 

To create new case,

```
# Go to CIME scripts directory
$ cd cime/scripts

# Set the PROJECT environment variable and replace PROJECT ID with an appropriate project number
# Bourne shell (sh, ksh, bash, sh)
$ export PROJECT=[PROJECT ID]
# C shell (csh, tcsh)
$ setenv PROJECT [PROJECT ID]

# Create UFS S2S case using the name "ufs.s2s.c384_t025" (the user can choose any name)
$ ./create_newcase --compset UFS_S2S --res C384_t025 --case ufs.s2s.c384_t025 --driver nuopc --run-unsupported
```

| Screenshot for creating new case |
|:-:|
| <img src="images/cmeps_v0.4/screen_shot_download_build_run_b.png"> |

To setup case, change its configuration (e.g. start time, wall clock limit for schedular, simulation time) and build,

```
$ cd ufs.s2s.c384_t025  # this is your "case root" directory selected above, and can be whatever name you choose
$ ./case.setup

# At this point you can check that files have been copied to the RUN directory successfully, 
# in two different ways.
# The first is by looking at namelists.
$ ./preview_namelists 
# You should see a log of successful file transfers.

# The second is by querying the run directory. The following command lists the namelist options that match the RUNDIR,
# and retrieves a specific directory name associated with RUNDIR.
$ ./xmlquery -p RUNDIR
# Now you can list the files. The RUN_DIR needs to be replaced with the directory name retrieved using the previous command.
$ ls [RUN_DIR]
# The previous two commands can be combined together with following one 
$ ls `./xmlquery -p RUNDIR | awk '{print $2}'`

# If the previous command returns an error, or preview_namelists does not appear successful, 
there could be a permission issue related with the input folders. Contact ufsfocusgroupcontact@gmail.com.

# Set start time
$ ./xmlchange RUN_REFDATE=2012-01-01
$ ./xmlchange RUN_STARTDATE=2012-01-01
$ ./xmlchange JOB_WALLCLOCK_TIME=00:30:00 # wall-clock time limit for job scheduler (optional)
$ ./xmlchange USER_REQUESTED_WALLTIME=00:30:00 # to be consistent with JOB_WALLCLOCK_TIME

# Turn off short term archiving
$ ./xmlchange DOUT_S=FALSE

# Submit a 1-hour cold start run to generate mediator restart
$ ./xmlchange ST
OP_OPTION=nhours
$ ./xmlchange STOP_N=1

# To use correct initial condition for CICE, edit user_nl_cice and add following line
# ice_ic = "$ENV{UGCSINPUTPATH}/cice5_model.res_2012010100.nc"

# Build case
$ ./case.build # on Cheyenne $ qcmd -- ./case.build

```

| Screenshot for successful build | 
|:-:|
| <img src="images/cmeps_v0.4/screen_shot_download_build_run_c.png"> |

To submit 1-hour cold start run,

```
$ ./case.submit

# Output appears in the case run directory:
# On Cheyenne:
$ cd /glade/scratch/<user>/ufs.s2s.c384_t025

# On Stampede2:
$ cd $SCRATCH/ufs.s2s.c384_t025

# On Theia:
$ cd /scratch4/NCEPDEV/nems/noscrub/<user>/cimecases/ufs.s2s.c384_t025
```

| Screenshot for directory structure of after 1-hour successful run | 
|:-:|
| <img src="images/cmeps_v0.4/screen_shot_download_build_run_d.png"> |


Then, model can be restarted using restart file generated by 1-hour simulation,

```
$ ./xmlchange MEDIATOR_READ_RESTART=TRUE
$ ./xmlchange STOP_OPTION=ndays
$ ./xmlchange STOP_N=1
$ ./case.submit
```

## FAQ

### Can I change the model resolution?

Not for this milestone. The only model resolution that is supported in this milestone is C384_t025 (atmosphere: C384 cubed sphere ~ 25 km, ocean/ice: 1/4 degree _tripolar_).

### How do I change the processor layout?

The Persistent Execution Threads (PET) layout affects the overall performance of the system. The following command shows the default PET layout of the case:

```
$ cd /path/to/UFSCOMP/cime/scripts/ufs.s2s.c384_t025
$ ./pelayout
```

To change the PET layout **temporarily**, the _xmlchange_ command is used. For example, the following commands are used to assign a custom PET layout for the c384_t025 resolution case:

```
$ cd /path/to/UFSCOMP/cime/scripts/ufs.s2s.c384_t025
$ ./xmlchange NTASKS_CPL=648
$ ./xmlchange NTASKS_ATM=648
$ ./xmlchange NTASKS_OCN=360
$ ./xmlchange NTASKS_ICE=360
$ ./xmlchange ROOTPE_CPL=0
$ ./xmlchange ROOTPE_ATM=0
$ ./xmlchange ROOTPE_OCN=648
$ ./xmlchange ROOTPE_ICE=1008
```

This will double the default number of PETs used for the ATM component and will assign 648 cores to ATM and CPL (Mediator), 360 cores to OCN and 360 cores to ICE components. In this setup, all the model components run concurrently and PETs will be distributed as 0-647 for ATM and CPL, 648-1007 for OCN and 1008-1367 for ICE components. Note that the PETs that are assigned to ATM component (FV3GFS) also includes the IO tasks (_write\_tasks\_per\_group_), which the default value set as 48. The real number of PETs that is used by the ATM component is 600 (648-48).

To change the default PET layout **permanently** for a specific case:

```
# Go to main configuration file used to define PET layout
$ cd /path/to/UFSCOMP/components/fv3/cime_config
# And find specific case in config_PETs.xml file and edit ntasks and rootpe elements in the XML file.
# For example, a%C384.+oi%tx0.25v1 is used to modify default PET layout for c384_t025 case. 
```

### How do I change the layout namelist option for FV3GFS?

The _layout_ namelist option mainly defines the processor layout on each tile and the number of PETs assigned to ATM component must equal _layout(1)\*layout(2)\*ntiles+write\_tasks\_per\_group*write\_groups_. In this case, _layout(1)_ indicates the number of sub-regions in X direction and _layout(2)_ in Y direction to specify two-dimensional decomposition ratios. For the cubed sphere, _ntiles_ should be 6, one tile for each face of the cubed sphere.

To change the default _layout_ option (6x8):

```
$ cd /path/to/UFSCOMP/cime/scripts/ufs.s2s.c384_t025

# Add following line to user_nl_fv3gfs 
layout = 6 12
```

This will set _layout(1)_ to 6 and _layout(2)_ to 12 and the total number of PETs used by the FV3GFS model will be 6x12*6 = 432 (except PETs used by IO).

Also note that if the layout namelist option is not provided by the user using _user\_nl\_fv3gfs_, then the CIME case control system will automatically calculate appropriate layout options by considering the total number of PETs assigned to ATM component and to the IO tasks (_write\_tasks\_per\_group*write\_groups_). In this case, the CIME case control system will define the layout option to have as close to a square two-dimensional decomposition as possible.


### How do I change number of IO tasks for FV3GFS?

In the current version of the CMEPS modeling system, FV3GFS namelist options are handled by the CIME. 

To change the default number of IO tasks (_write\_tasks\_per\_group_, 48):

```
$ cd /path/to/UFSCOMP/cime/scripts/ufs.s2s.c384_t025

# Add following line to user_nl_fv3gfs 
write_tasks_per_group = 72
```

This will increase the IO tasks by 50% over the default (48+24=72).

CIME calculates and modifies the FV3GFS **layout** namelist parameter (input.nml) automatically.


### How do I adjust the wallclock time for jobs submitted to the batch system?

For a new case, pass the --walltime parameter to create_newcase.  For example, to default the job time to 20 minutes, you would use this command:

```
$ ./create_newcase --compset UFS_S2S --res C384_t025 --case ufs.s2s.c384_t025.tw --driver nuopc --run-unsupported --walltime=00:20:00
```

Alternatively, the _xmlchange_ command is also used to change wallclock time and job submission queue for an existing case:

```
# the following command sets job time to 20 minutes
$ ./xmlchange JOB_WALLCLOCK_TIME=00:20:00
$ ./xmlchange USER_REQUESTED_WALLTIME=00:20:00

# the following command changes the queue from regular to premium on NCAR's Cheyenne system
$ ./xmlchange JOB_QUEUE=premium
```
### How do I restart the coupled system?

The current version of the coupled system includes two different restart option to support different variety of applications:

* **Option 1:** Restarting only Mediator component (_MEDIATOR\_READ\_RESTART_)
* **Option 2:** Restarting all components including Mediator (_CONTINUE\_RUN_)

**Option 1:**

To run the system concurrently, an initial set of surface fluxes must be available to the Mediator. This capability was implemented to match the existing protocol used in the UFS. The basic procedure is to **(1)** run a cold start run sequence for one hour so the Mediator can write out a restart file, and then **(2)** run the system again with the Mediator set to read this restart file (containing surfaces fluxes for the first time-step) while the other components read in their original initial conditions. The following commands can be used to restart the coupled system with only the Mediator reading in a restart file.

```
$ ./xmlchange MEDIATOR_READ_RESTART=TRUE
$ ./xmlchange STOP_OPTION=ndays
$ ./xmlchange STOP_N=1
$ ./case.submit
```

Just as with the **CONTINUE_RUN** option, the modeling system will also use the warm start run sequence when _MEDIATOR\_READ\_RESTART_ is set as TRUE so that the model component will run concurrently.

**Option 2:**

In this case, the coupled system should be run for at least 1 hour (or more precisely two slow coupling time steps) forecast period before restarting (cold run sequence). To restart the model, re-submit a case after the previous run by setting **CONTINUE_RUN** XML option to **TRUE** using xmlchange.

```
$ cd /path/to/UFSCOMP/cime/scripts/ufs.s2s.c384_t025  # back to your case root
$ ./xmlchange CONTINUE_RUN=TRUE
$ ./xmlchange STOP_OPTION=ndays
$ ./xmlchange STOP_N=1
$ ./case.submit
```

In this case, the modeling system will use the warm start run sequence which allows concurrency.

### How do I change the initial conditions?

The input file directories are set in the XML file _/path/to/UFSCOMP/cime/config/cesm/machines/config\_machines.xml_. Note that this file is divided into sections, one for each supported platform (machine).  This file sets the following three environment variables:

* **UGCSINPUTPATH**: directory containing initial conditions
* **UGCSFIXEDFILEPATH**: fixed files for FV3GFS such as topography, land-sea mask and land use types for different model resolutions 
* **UGCSADDONPATH**: fixed files for mediator such as grid spec file for desired FV3GFS model resolution

The relevant entries for each directory can be found under special XML element called as **machine**. For example, the **\<machine MACH="cheyenne">** element points to machine dependent entries for Cheyenne.

The default directories for Cheyenne, Stampede2 and Theia are as follows:

```
Cheyenne:
<env name="UGCSINPUTPATH">/glade/work/turuncu/FV3GFS/benchmark-inputs/2012010100/gfs/fcst</env>
<env name="UGCSFIXEDFILEPATH">/glade/work/turuncu/FV3GFS/fix_am</env>
<env name="UGCSADDONPATH">/glade/work/turuncu/FV3GFS/addon</env>

Stampede2:
<env name="UGCSINPUTPATH">/scratch/01118/tg803972/FV3GFS/benchmark-inputs/2012010100/gfs/fcst</env>
<env name="UGCSFIXEDFILEPATH">/scratch/01118/tg803972/FV3GFS/fix_am</env>
<env name="UGCSADDONPATH">/scratch/01118/tg803972/FV3GFS/addon</env>

Theia:
<env name="UGCSINPUTPATH">/scratch4/NCEPDEV/nems/noscrub/Rocky.Dunlap/INPUTDATA/benchmark-inputs/2012010100/gfs/fcst</env>
<env name="UGCSFIXEDFILEPATH">/scratch4/NCEPDEV/nems/noscrub/Rocky.Dunlap/INPUTDATA/fix_am</env>
<env name="UGCSADDONPATH">/scratch4/NCEPDEV/nems/noscrub/Rocky.Dunlap/INPUTDATA/addon</env>
```

There are four different initial conditions for the C384/0.25 degree resolution available with this release, each based on CFS analyses: 2012-01-01, 2012-04-01, 2012-07-01 and 2012-10-01.  

There are several steps to modify the initial condition of the coupled system:

**1.** Update the UGCSINPUTPATH variable to point to the desired directory containing the initial conditions

* Make the change in _/path/to/UFSCOMP/cime/config/cesm/machines/config\_machines.xml_.  This will set the default path used for all new cases created *after* the change.

* In an existing case, make the change in _env\_machine\_specific.xml_ in the case root directory. This will only affect this single case.

**2.** Update the ice namelist to point to the correct initial condition file

* The ice component needs to be manually updated to point to the correct initial conditions file. To update the initial conditions for the ice component, modify the _user\_nl\_cice_ file in the case root and set _ice\_ic_ to the full path of the ice initial conditions file. For example, initial conditions for date 2012010100 should be provided as follows:

   For example, the user_nl_cice would look like this:
   
   ```
   !----------------------------------------------------------------------------------
   ! Users should add all user specific namelist changes below in the form of 
   !   namelist_var = new_namelist_value 
   ! Note - that it does not matter what namelist group the namelist_var belongs to
   !----------------------------------------------------------------------------------

   ice_ic = "$ENV{UGCSINPUTPATH}/cice5_model.res_2012010100.nc"
   ```
    
**3.** Modify the start date of the simulation

* The start date of the simulation needs to be set to the date of the new initial condition. This is done using _xmlchange_ in your case root directory. Then, CIME will update date related namelist options for _model\_configure_ automatically. For example:

   ```
   $ ./xmlchange RUN_REFDATE=2012-01-01
   $ ./xmlchange RUN_STARTDATE=2012-01-01
   ```

### How do I modify namelist/configuration of model components?

CIME interface of each model component is mainly extended to allow manual modification of the namelist options. This is maintained by individual files (_user\_nl\_cice_ for CICE, _user\_nl\_mom_ for MOM, _user\_nl\_fv3gfs_ for FV3GFS and _user\_nl\_cpl_ for Mediator). 

  
   
### How do I compile/run in debug mode?

Running in debug mode will enable compiler checks and turn on additional diagnostic output including the ESMF PET logs (one for each MPI task). Running in debug mode is recommended if you run into an issue or plan to make any code changes.

In your case directory:

```
$ ./xmlchange DEBUG=TRUE
$ ./case.build --clean-all
$ ./case.build
``` 

### How do I dump mediator output?

The mediator fields (or history) can be written to disk to check exchanged fields among model components. Due to the large volume of data that will be written to the disk, it is better to keep the simulation length relatively short (i.e., couple of hours or days).


In your case directory:

```
$ ./xmlchange HIST_OPTION=nsteps
$ ./xmlchange HIST_N=1
$ ./xmlchange STOP_OPTION=nhours
$ ./xmlchange STOP_N=3
```

This will activate writing history files to disk and limit simulation time as 3-hours.

### Where do I see the timing profile of a run?

After a run completes, the timing information is copied into the `timing` directory under your case root. The timing summary file has the name `cesm_timing.CASE-NAME.XXX.YYY`. Detailed timing of individual parts of the system is available in the `cesm.ESMF_Profile.summary.XXX.YYY` file.

## Validation

The purpose of the CMEPS 0.5 milestone validation is to show that components used in the UFS S2S application (FV3GFS, MOM6, and CICE5) coupled through the CMEPS Mediator show similar physical results as the same components coupled through the NEMS Mediator. The results in this section are from simulations that were performed on Theia.

The CMEPS 0.5 milestone was validated against S2S Benchmark 1 (BM1), which was organized by the NOAA Environmental Modeling Center. The BM1 milestone was a preliminary effort to validate the coupled FV3GFS-MOM6-CICE5 system, which uses the NEMS mediator. The Benchmark showed that the BM1 code could run a set of CFSR-based initial conditions for January, April, July and October for a seven year period (2011-2017), each run for 35 days. More complete results and initial conclusions from BM1 are [available here](https://drive.google.com/drive/folders/1-nvaaJuqbYHvkNrP24KynnGY__WJhqPq?usp=sharing). 

**In this section, the original BM-1 milestone is called NEMS-BM1. The CMEPS 0.5 milestone is referred to as CMEPS-BM1 (v0.5) or just CMEPS-BM1. The validation of CMEPS-BM1 against NEMS-BM1 was only done for one year, 2012.**

### Sea Ice

The comparison of the simulated total ice area time-series for the NEMS-BM1, CMEPS-BM1 simulations are given in Fig. 1. It is shown that both NEMS-BM1, CMEPS-BM1 simulations produce very similar temporal behavior in the Northern Hemisphere for all four initial condition but they differ in the Southern Hemisphere especially for July and October initial conditions.

|   |
|:-:|
| <img src="images/cmeps_v0.5/NH.aice.jpg"> |
| *Figure 1a: Comparison of total ice area time series in the Northern Hemisphere for all initial conditions.* |
| <img src="images/cmeps_v0.5/SH.aice.jpg"> |
| *Figure 1b: Comparison of total ice area time series in the Southern Hemisphere for all initial conditions.* |


In addition to the total ice area time-series, sea ice concentration and thickness are also compared for the NEMS-BM1, and CMEPS-BM1 simulations (Fig. 2-9) . In general, CMEPS-BM1 is able to reproduce the main characteristics and spatial distribution of the sea ice for both Northern and Southern Hemisphere, when it is compared with NEMS-BM1 and CMEPS-BM1. The results also reveal that the spatial distribution of ice concentration is overestimated by CMEPS-BM1 in the Southern Hemisphere for April and July cases. While the only modified component is the mediator for this milestone, the minor difference in the results relative to CMEPS v0.3 is explained with the changes in the mediator component itself. 

#### January

|   |
|:-:|
| <img src="images/cmeps_v0.5/NH.aice.20120101.jpg"> |
| *Figure 2a: Comparison of spatial distribution of ice concentration (aice) in the Northern Hemisphere on the last day of the simulation (2012-01-23) for the run with January 2012 initial conditions.* |
| <img src="images/cmeps_v0.5/SH.aice.20120101.jpg"> |
| *Figure 2b: Comparison of spatial distribution of ice concentration (aice) in the Southern Hemisphere on last day of the simulation (2012-01-23) for the run with January 2012 initial conditions.* |

|   |
|:-:|
| <img src="images/cmeps_v0.5/SH.hi.20120101.jpg"> |
| *Figure 3a: Comparison of spatial distribution of ice thickness (hi) in the Southern Hemisphere on last day of the simulation (2012-01-23) for the run with January 2012 initial conditions.* |
| <img src="images/cmeps_v0.5/SH.hi.20120101.jpg"> |
| *Figure 3b: Comparison of spatial distribution of ice thickness (hi) in the Southern Hemisphere on last day of the simulation (2012-01-23) for the run with January 2012 initial conditions.* |

#### April

|   |
|:-:|
| <img src="images/cmeps_v0.5/NH.aice.20120401.jpg"> |
| *Figure 4a: Comparison of spatial distribution of ice concentration (aice) in the Northern Hemisphere on the last day of the simulation (2012-04-23) for the run with April 2012 initial conditions.* |
| <img src="images/cmeps_v0.5/SH.aice.20120401.jpg"> |
| *Figure 4b: Comparison of spatial distribution of ice concentration (aice) in the Southern Hemisphere on last day of the simulation (2012-04-23) for the run with April 2012 initial conditions.* |

|   |
|:-:|
| <img src="images/cmeps_v0.5/SH.hi.20120401.jpg"> |
| *Figure 5a: Comparison of spatial distribution of ice thickness (hi) in the Southern Hemisphere on last day of the simulation (2012-04-23) for the run with April 2012 initial conditions.* |
| <img src="images/cmeps_v0.5/SH.hi.20120401.jpg"> |
| *Figure 5b: Comparison of spatial distribution of ice thickness (hi) in the Southern Hemisphere on last day of the simulation (2012-04-23) for the run with April 2012 initial conditions.* |

#### July

|   |
|:-:|
| <img src="images/cmeps_v0.5/NH.aice.20120701.jpg"> |
| *Figure 6a: Comparison of spatial distribution of ice concentration (aice) in the Northern Hemisphere on the last day of the simulation (2012-07-23) for the run with July 2012 initial conditions.* |
| <img src="images/cmeps_v0.5/SH.aice.20120701.jpg"> |
| *Figure 6b: Comparison of spatial distribution of ice concentration (aice) in the Southern Hemisphere on last day of the simulation (2012-07-23) for the run with July 2012 initial conditions.* |

|   |
|:-:|
| <img src="images/cmeps_v0.5/SH.hi.20120701.jpg"> |
| *Figure 7a: Comparison of spatial distribution of ice thickness (hi) in the Southern Hemisphere on last day of the simulation (2012-07-23) for the run with July 2012 initial conditions.* |
| <img src="images/cmeps_v0.5/SH.hi.20120701.jpg"> |
| *Figure 7b: Comparison of spatial distribution of ice thickness (hi) in the Southern Hemisphere on last day of the simulation (2012-07-23) for the run with July 2012 initial conditions.* |


#### October

|   |
|:-:|
| <img src="images/cmeps_v0.5/NH.aice.20121001.jpg"> |
| *Figure 8a: Comparison of spatial distribution of ice concentration (aice) in the Northern Hemisphere on the last day of the simulation (2012-10-23) for the run with October 2012 initial conditions.* |
| <img src="images/cmeps_v0.5/SH.aice.20121001.jpg"> |
| *Figure 8b: Comparison of spatial distribution of ice concentration (aice) in the Southern Hemisphere on last day of the simulation (2012-10-23) for the run with October 2012 initial conditions.* |

|   |
|:-:|
| <img src="images/cmeps_v0.5/SH.hi.20121001.jpg"> |
| *Figure 9a: Comparison of spatial distribution of ice thickness (hi) in the Southern Hemisphere on last day of the simulation (2012-10-23) for the run with October 2012 initial conditions.* |
| <img src="images/cmeps_v0.5/SH.hi.20121001.jpg"> |
| *Figure 9b: Comparison of spatial distribution of ice thickness (hi) in the Southern Hemisphere on last day of the simulation (2012-10-23) for the run with October 2012 initial conditions.* |

### Sea Surface Temperature

As a part of analysis of CMEPS-BM1 simulation, both spatial and temporal analysis of SST field is performed. Figure 10a-d shows the SST anomaly maps, which is derived from the results of the NEMS-BM1 and CMEPS-BM1 simulations for January, April, July and October 2012. CMEPS-BM1 is able to reproduce the main spatial characteristics of NEMS-BM1 simulations along with slight differences. There is no persistent systematic error in the results such as strong negative or positive bias in a particular region.   

|   |
|:-:|
| <img src="images/cmeps_v0.5/plot_2d_sst_2012012800.png"> | 
| *Figure 10a: SST map of NEMS-BM1 and CMEPS-BM1 v0.5 for 28 January 2012.* |
| <img src="images/cmeps_v0.5/plot_2d_sst_2012042800.png"> | 
| *Figure 10b: SST map of NEMS-BM1 and CMEPS-BM1 v0.5 for 28 April 2012.* | 
| <img src="images/cmeps_v0.5/plot_2d_sst_2012072300.png"> | 
| *Figure 10c: SST map of NEMS-BM1 and CMEPS-BM1 v0.5 for 23 July 2012.* | 
| <img src="images/cmeps_v0.5/plot_2d_sst_2012102300.png"> | 
| *Figure 10d: SST map of NEMS-BM1 and CMEPS-BM1 v0.5 for 23 October 2012.* |   


Figure 11 shows the evolution of SST for each defined sub-region (see Figure 4 on [0.3 milestone page](https://github.com/ESCOMP/UFSCOMP/wiki/Milestone:-CMEPS-0.3)). The results of CMEPS-BM1 simulations are consistent with the results of NEMS-BM1 simulation along with slight differences, which might be related to the differences seen in the surface flux variables.

|   |
|:-:|
| <img src="images/cmeps_v0.5/plot_1d_sst_201201.png"> | 
| *Figure 11a: Time series of NEMS-BM1 and CMEPS-BM1 v0.5 for January 2012 initial condition.* |
| <img src="images/cmeps_v0.5/plot_1d_sst_201204.png"> | 
| *Figure 11b: Time series of NEMS-BM1 and CMEPS-BM1 v0.5 for April 2012 initial condition.* | 
| <img src="images/cmeps_v0.5/plot_1d_sst_201207.png"> | 
| *Figure 11c: Time series of NEMS-BM1 and CMEPS-BM1 v0.5 for July 2012 initial condition.* | 
| <img src="images/cmeps_v0.5/plot_1d_sst_201210.png"> | 
| *Figure 11d: Time series of NEMS-BM1 and CMEPS-BM1 v0.5 for October 2012 initial condition.* | 

### Surface Heat Flux Variables

The initial analysis of the surface heat flux variables (shortwave and long-wave radiation, latent and sensible heat fluxes) is summarized in following figures for four initial conditions. The comparison of NEMS-BM1 and CMEPS-BM1 indicates that CMEPS-BM1 is able to reproduce main characteristics of the temporal behavior of NEMS-BM1 simulation first two weeks and model results start diverging after that. In this case, the internal variability of the modeling system starts to dominate the solution.

#### January

|   |
|:-:|
| <img src="images/cmeps_v0.5/plot_1d_sw_201201.png"> |
| *Figure 12a: Time-series of shortwave radiation for January 2012 initial conditions.* |
| <img src="images/cmeps_v0.5/plot_1d_lw_201201.png"> |
| *Figure 12b: Time-series of longwave radiation for January 2012 initial conditions.* | 
| <img src="images/cmeps_v0.5/plot_1d_latent_201201.png"> |
| *Figure 12c: Time-series of latent heat for January 2012 initial conditions.* | 
| <img src="images/cmeps_v0.5/plot_1d_sensible_201201.png"> |
| *Figure 12d: Time-series of sensible heat for January 2012 initial conditions.* |   


#### April

|   |
|:-:|
| <img src="images/cmeps_v0.5/plot_1d_sw_201204.png"> |
| *Figure 13a: Time-series of shortwave radiation for April 2012 initial conditions.* |
| <img src="images/cmeps_v0.5/plot_1d_lw_201204.png"> |
| *Figure 13b: Time-series of longwave radiation for April 2012 initial conditions.* | 
| <img src="images/cmeps_v0.5/plot_1d_latent_201204.png"> |
| *Figure 13c: Time-series of latent heat for April 2012 initial conditions.* | 
| <img src="images/cmeps_v0.5/plot_1d_sensible_201204.png"> |
| *Figure 13d: Time-series of sensible heat for April 2012 initial conditions.* |   

#### July

|   |
|:-:|
| <img src="images/cmeps_v0.5/plot_1d_sw_201207.png"> |
| *Figure 14a: Time-series of shortwave radiation for July 2012 initial conditions.* |
| <img src="images/cmeps_v0.5/plot_1d_lw_201207.png"> |
| *Figure 14b: Time-series of longwave radiation for July 2012 initial conditions.* | 
| <img src="images/cmeps_v0.5/plot_1d_latent_201207.png"> |
| *Figure 14c: Time-series of latent heat for July 2012 initial conditions.* | 
| <img src="images/cmeps_v0.5/plot_1d_sensible_201207.png"> |
| *Figure 14d: Time-series of sensible heat for July 2012 initial conditions.* | 


#### October

|   |
|:-:|
| <img src="images/cmeps_v0.5/plot_1d_sw_201210.png"> |
| *Figure 15a: Time-series of shortwave radiation for October 2012 initial conditions.* |
| <img src="images/cmeps_v0.5/plot_1d_lw_201210.png"> |
| *Figure 15b: Time-series of longwave radiation for October 2012 initial conditions.* | 
| <img src="images/cmeps_v0.5/plot_1d_latent_201210.png"> |
| *Figure 15c: Time-series of latent heat for October 2012 initial conditions.* | 
| <img src="images/cmeps_v0.5/plot_1d_sensible_201210.png"> |
| *Figure 15d: Time-series of sensible heat for October 2012 initial conditions.* |