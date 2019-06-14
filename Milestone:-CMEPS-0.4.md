## Overview

In this milestone, the Community Mediator for Earth Prediction Systems ([CMEPS](https://github.com/ESCOMP/CMEPS)) is used to couple NOAA's [Unified Forecast System (UFS)](https://www.weather.gov/sti/stimodeling_nggps_implementation) Subseasonal-to-Seasonal model components: the Global Forecast System (GFS) using NOAA GFDL's Finite Volume Cubed Sphere (FV3) dynamical core ([FV3GFS](https://vlab.ncep.noaa.gov/web/fv3gfs)), the Modular Ocean Model ([MOM6](https://www.gfdl.noaa.gov/mom-ocean-model/)) and the Los Alamos sea ice model ([CICE](https://buildmedia.readthedocs.org/media/pdf/cice-consortium-cice/latest/cice-consortium-cice.pdf)). The Common Infrastructure for Modeling the Earth ([CIME](http://esmci.github.io/cime/)) community workflow software is used. This is not an official release of the UFS code.

CMEPS and CIME were extended to support existing behaviors of the UFS Subseasonal-to-Seasonal system to reduce any differences between the systems. UFS uses a special sequential cold start run sequence to generate an initial set of surface fluxes. The system is then restarted with only the Mediator reading in the initial fluxes and the atmosphere, ocean, and ice components reading in their initial conditions. This behavior is reproduced using CMEPS. See the FAQ for [specific instructions](#how-do-i-generate-an-initial-set-of-fluxes-for-the-mediator) on how to generate an initial set of surface fluxes and restart only the Mediator.

The NEMS (NOAA Environmental Modeling System) Mediator is not currently fully conservative when remapping surface fluxes between model grids: a special nearest neighbor fill is used along the coastline to ensure physically realistic values are available in cells where masking mismatches would otherwise leave unmapped values.  Although CMEPS has a conservative option and support for fractional surface types, the NEMS nearest neighbor fills were implemented in CMEPS so that the two Mediators would have similar behavior. In a future release, the fully conservative option will be enabled.

Validation of the coupled system is unchanged from the CMEPS 0.3 release. Details can be found on that [release page](https://github.com/ESCOMP/UFSCOMP/wiki/Milestone:-CMEPS-0.3).

## Updates 

This is an incremental release (CMEPS 0.4) of the CMEPS with the following differences compared to [CMEPS 0.3](https://github.com/ESCOMP/UFSCOMP/wiki/Milestone:-CMEPS-0.3):

**Code Changes:**

* The FV3GFS namelist is properly handled by CIME with support for changing PET layout and write component tasks. Several PET layout configuration have been verified to run on the supported platforms.

**Namelist Changes:**

* **Mediator:**

  * _flux\_convergence\_max\_iteration_ is changed from 2 to 5
  * _flux\_convergence_ is changed from 0.0 to 0.01

* **CICE:**

  * _tfrz\_option_ namelist option is changed from 'mushy' (the deafult) to 'linear\_salt'
  * _ustar\_min_ namelist option is changed from 0.005 to 0.0005 to be consistent with NEMS-BM1 runs (see [CMEPS 0.3](https://github.com/ESCOMP/UFSCOMP/wiki/Milestone:-CMEPS-0.3) for more information)
  * _highfreq_ namelist option is changed from .true. to .false.
  * _fbot\_xfer\_type_ namelist option is set to 'constant' to be consistent with NEMS-BM1 runs

* **FV3GFS:**
  
  *  _h2o\_phys_ namelist option is changed from .false. to .true. to be consistent with NEMS-BM1 runs (it requires addtional input file, global_h2oprdlos.f77)

**Others:**

  * An initial performance [timing table](https://github.com/ESCOMP/UFSCOMP/wiki/Timing-Tables) was created including sample timings on NCAR's Cheyenne and TACC's Stampede2 using different PET layouts.

## Supported Platforms
* Cheyenne/NCAR
* Stampede2/XSEDE

## Download, Build and Run

Currently, the UFSCOMP, [CMEPS](https://github.com/ESCOMP/CMEPS.git), [CIME](https://github.com/ESMCI/cime.git) and model components [MOM6](https://github.com/NCAR/MOM6.git) and [CICE](https://github.com/mvertens/CESM_CICE5.git) are distributed using public repositories but [FV3GFS](https://github.com/uturuncoglu/FV3) is a private repository on GitHub and requires additional step to add user as a collaborator. Please send a mail to [here](mailto:turuncu@ucar.edu) to get access for private FV3GFS repository.

**To download, run and build:**

```
# Clone UFSCOMP umbrella repository
$ git clone https://github.com/ESCOMP/UFSCOMP.git
$ cd UFSCOMP
# To checkout the tag for this milestone (not yet available):
$ git checkout cmeps_v0.4
# To checkout the development branches (with continued commits):
$ git checkout app_fv3gfs-cmeps

# Check out all model components and CIME
# Note that there is no need to use separate Externals.cfg file for Stampede2 and Theia anymore
$ ./manage_externals/checkout_externals

# Goto CIME scripts directory
$ cd cime/scripts

# Set PROJECT environment variable. Please, replace PROJECT ID with appropriate project number
# Bourne shell (sh, ksh, bash, sh)
$ export PROJECT=[PROJECT ID]
# C shell (csh, tcsh)
$ setenv PROJECT [PROJECT ID]

# Create UFS S2S case using the name "ufs.s2s.c384_t025" (the user can choose any name)
$ ./create_newcase --compset UFS_S2S --res C384_t025 --case ufs.s2s.c384_t025 --driver nuopc --run-unsupported

# Setup
$ cd ufs.s2s.c384_t025  # this is your "case root" directory selected above, and can be whatever name you choose
$ ./case.setup

# Set start time
$ ./xmlchange RUN_REFDATE=2012-01-01
$ ./xmlchange RUN_STARTDATE=2012-01-01
$ ./xmlchange JOB_WALLCLOCK_TIME=00:30:00 # wall-clock time limit for job scheduler (optional)

# Turn off short term archiving
$ ./xmlchange DOUT_S=FALSE

# Submit a 1-hour cold start run to generate mediator restart
$ ./xmlchange STOP_OPTION=nhours
$ ./xmlchange STOP_N=1

# To use correct initial condition for CICE, edit user_nl_cice and add following line
# ice_ic = "$ENV{UGCSINPUTPATH}/cice5_model.res_2012010100.nc"

# Build and Submit case
$ ./case.build # on Cheyenne $ qcmd -- ./case.build
$ ./case.submit

# Output appears in the case run directory:
# On Cheyenne:
$ cd /glade/scratch/<user>/ufs.s2s.c384_t025

# On Stampede2:
$ cd $SCRATCH/ufs.s2s.c384_t025

# On Theia:
$ cd /scratch4/NCEPDEV/nems/noscrub/<user>/cimecases/ufs.s2s.c384_t025

# Then model can be restarted using restart file generated by 1-hour simulation
$ ./xmlchange MEDIATOR_READ_RESTART=TRUE
$ ./xmlchange STOP_OPTION=ndays
$ ./xmlchange STOP_N=1
$ ./case.submit
```

**List of output files after 1-hour cold start run:**

**FV3GFS:**

```
atmos_4xdaily.tile1.nc # 3d atmspheric variables on pressure levels for tile 1
atmos_4xdaily.tile2.nc # 3d atmspheric variables on pressure levels for tile 2
atmos_4xdaily.tile3.nc # 3d atmspheric variables on pressure levels for tile 3
atmos_4xdaily.tile4.nc # 3d atmspheric variables on pressure levels for tile 4
atmos_4xdaily.tile5.nc # 3d atmspheric variables on pressure levels for tile 5
atmos_4xdaily.tile6.nc # 3d atmspheric variables on pressure levels for tile 6
atmos_static.tile1.nc # static data related with vertical levels for tile 1
atmos_static.tile2.nc # static data related with vertical levels for tile 2
atmos_static.tile3.nc # static data related with vertical levels for tile 3
atmos_static.tile4.nc # static data related with vertical levels for tile 4
atmos_static.tile5.nc # static data related with vertical levels for tile 5
atmos_static.tile6.nc # static data related with vertical levels for tile 6
dynf000.nc # 3d regridded output (one file for each hour for first day) - inital time
dynf001.nc # 3d regridded output (one file for each hour for first day) - 1st hour
sfcf000.nc # 2d regridded output (one file for each hour for first day) - inital time
sfcf001.nc # 2d regridded output (one file for each hour for first day) - 1st hour
```

**CICE:**

After 1-hour could run, there won't be CICE output because CICE uses 6-hours interval to write output by default. The following list of files are given as an example after running a warm restart and 1 day simulation (one history file for each interval).

```
ufs.s2s.c384_t025.jan.jun10.cice.h2_06h.2012-01-01-21600.nc
ufs.s2s.c384_t025.jan.jun10.cice.h2_06h.2012-01-01-43200.nc
ufs.s2s.c384_t025.jan.jun10.cice.h2_06h.2012-01-01-64800.nc
ufs.s2s.c384_t025.jan.jun10.cice.h2_06h.2012-01-02-00000.nc
```

**MOM6:**

```
ufs.s2s.c384_t025.jan.one.hour.mom6.frc._2012_01_01_03600.nc # MOM6 forcing output
ufs.s2s.c384_t025.jan.one.hour.mom6.hmz._2012_01_01_03600.nc # MOM6 forcing output
ufs.s2s.c384_t025.jan.one.hour.mom6.prog._2012_01_01_03600.nc # MOM6 prognostic output
ufs.s2s.c384_t025.jan.one.hour.mom6.r.2012-01-01-03600.nc # MOM6 restart file (part 1) 
ufs.s2s.c384_t025.jan.one.hour.mom6.r.2012-01-01-03600_1.nc # MOM6 restart file (part 2)
ufs.s2s.c384_t025.jan.one.hour.mom6.r.2012-01-01-03600_2.nc # MOM6 restart file (part 3)
ufs.s2s.c384_t025.jan.one.hour.mom6.r.2012-01-01-03600_3.nc # MOM6 restart file (part 4)
ufs.s2s.c384_t025.jan.one.hour.mom6.r.2012-01-01-03600_4.nc # MOM6 restart file (part 5)
ufs.s2s.c384_t025.jan.one.hour.mom6.sfc._2012_01_01_03600.nc # MOM6 surface (2d) output
ufs.s2s.c384_t025.jan.one.hour.mom6.sfc.day._2012_01_01_03600.nc # MOM6 surface (2d) output (daily averages)
ufs.s2s.c384_t025.jan.one.hour.mom6.static.nc # MOM6 static variables such as bathymetry, grid information etc.
Vertical_coordinate.nc # MOM6 vertical coordinate information
```

**Mediator:**

```
ufs.s2s.c384_t025.jan.one.hour.cpl.r.2012-01-01-03600.nc # coupler restart file
```


## FAQ

### How do I change the model resolutions?

The only model resolution that is supported in this milestone is C384_t025 (atmosphere: C384 cubed sphere ~ 25 km, ocean/ice: 1/4 degree tripolar).

The _cubed sphere_ grid is based on a decomposition of the sphere into six identical regions, obtained by projecting the sides of a circumscribed cube onto a spherical surface and it is mainly designed to be computationally efficient. More information about the cubed sphere grid can be found in [here](https://www.gfdl.noaa.gov/fv3/fv3-grids/).

The _tripolar_ grid is used to avoid a singularity at the North Pole (see section 6.2 [here](http://stream1.cmatc.cn/pub/comet/MarineMeteorologyOceans/ocean_models/comet/oceans/ocean_models/print.htm) for a visualization). Ocean and sea ice components use this grid because the poles are located in the land masses of northern Canada and northern Russia, in addition to one at the South Pole. In this case, there is no artificial land mass inserted at the geographic North Pole, which is something that usually is done for numerical reasons if a spherical coordinate grid is used in the Arctic.

### How do I change the processor (PET) layout?

The Persistent Execution Threads (PET) layout affects the overall performance of the system. The following command shows the default PE layout of the case:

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

This will double default number of used PETs for the ATM component and assign 648 cores to ATM and CPL (Mediator), 360 cores to OCN and 360 cores to ICE components. In this setup, all the model components run concurrently and PETs will be distributed as 0-647 for ATM and CPL, 648-1007 for OCN and 1008-1367 for ICE components. Note that the PETs that are assigned to ATM component (FV3GFS) also includes the IO tasks (_write\_tasks\_per\_group_), which the default value set as 48. The real number of PETs that is used by the ATM component is 600 (648-48).

To change the default PET layout **permanently** for a specific case:

```
# Go to main configuration file used to define PET layout
$ cd /path/to/UFSCOMP/components/fv3/cime_config
# And find specific case in config_PETs.xml file and edit ntasks and rootpe elements in the XML file.
# For example, a%C384.+oi%tx0.25v1 is used to modify default PET layout for c384_t025 case. 
```

### How do I change layout namelist option for FV3GFS

The _layout_ namelist option mainly defines the processor layout on each tile and the number of PETs assigned to ATM component must equal _layout(1)\*layout(2)\*ntiles+write\_tasks\_per\_group*write\_groups_. In this case, _layout(1)_ indicates the number of sub-regions in X direction and _layout(2)_ in Y direction to specify two-dimensional decomposition ratios. For the cubed sphere, _ntiles_ should be 6, one tile for each face of the cubed sphere.

To change the default _layout_ option (6x8):

```
$ cd /path/to/UFSCOMP/cime/scripts/ufs.s2s.c384_t025

# Add following line to user_nl_fv3gfs 
layout = 6 12
```

This will set _layout(1)_ to 6 and _layout(2)_ to 12 and the total number of PETs used by the FV3 model will be 6x12*6 = 432 (except PETs used by IO).

Also note that if the layout namelist option is not provided by the user using _user\_nl\_fv3gfs_, then the CIME case control system will automatically calculate appropriate layout options by considering the total number of PETs assigned to ATM component and to the IO tasks (_write\_tasks\_per\_group*write\_groups_). In this case, the CIME case control system will define the layout option to have as close to a square two-dimensional decomposition as possible.


### How do I change number of IO tasks for FV3GFS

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
# the collowing command sets job time to 20 minutes
$ ./xmlchange JOB_WALLCLOCK_TIME=00:20:00

# the following command changes the queue from regular to premium on NCAR's Cheyenne system
$ ./xmlchange JOB_QUEUE=premium
```

### How do I restart the coupled system?

The coupled system should be run for at least 1 hour (or more precisely two slow coupling time steps) forecast period before restarting (cold run sequence). To restart the model, re-submit a case after the previous run by setting **CONTINUE_RUN** XML option to **TRUE** using xmlchange.

```
$ cd /path/to/UFSCOMP/cime/scripts/ufs.s2s.c384_t025  # back to your case root
$ ./xmlchange CONTINUE_RUN=TRUE
$ ./xmlchange STOP_OPTION=ndays
$ ./xmlchange STOP_N=1
$ ./case.submit
```

In this case, the modeling system will use the warm start run sequence which allows concurrency.

**Cold run sequence:** The first cold start sequence initializes components using a minimal set of files. The cold start sequence only needs to run for an hour. However, it is also possible to have longer initial run to restart the model.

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

**Warm run sequence:** The second run sequence, shown below, is for the time integration loop. It is initialized by restart files generated by the cold start sequence. The inner (fast) and outer (slow) coupling intervals are both set to 1800 seconds.  In general the outer loop coupling interval must be a multiple of the inner loop interval.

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

### How do I generate an initial set of surface fluxes for the Mediator?

To run the system concurrently, an initial set of surface fluxes must be available to the Mediator. This capability was implemented to match the existing protocol used in the UFS. The basic procedure is to (1) run a cold start run sequence for one hour so the Mediator can write out a restart file, and then (2) run the system again with the Mediator set to read this restart file (containing surfaces fluxes for the first timestep) while the other components read in their original initial conditions.  The detailed steps are as follows:

**1.** Run the model for 1 hour to produce a Mediator restart file.

```
$ ./create_newcase --compset UFS_S2S --res C384_t025 --case ufs.s2s.c384_t025.20120101 --driver nuopc --run-unsupported
$ cd ufs.s2s.c384_t025.20120101
$ ./case.setup
$ ./case.build
$ ./xmlchange DOUT_S=FALSE # no follow-up job submission for archiving
$ ./xmlchange STOP_N=1
$ ./xmlchange STOP_OPTION=nhours
$ ./case.submit
```

**2.** Restart the coupled system with only the Mediator reading in a restart file.

```
$ ./xmlchange MEDIATOR_READ_RESTART=TRUE
$ ./xmlchange STOP_OPTION=ndays
$ ./xmlchange STOP_N=1
$ ./case.submit
```

Just as with the **CONTINUE_RUN** option, the modeling system will also use the warm start run sequence when MEDIATOR_READ_RESTART is set as TRUE so that the model component will run concurrently.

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
<env name="UGCSINPUTPATH">/work/06242/tg855414/stampede2/FV3GFS/benchmark-inputs/2012010100/gfs/fcst</env>
<env name="UGCSFIXEDFILEPATH">/work/06242/tg855414/stampede2/FV3GFS/fix_am</env>
<env name="UGCSADDONPATH">/work/06242/tg855414/stampede2/FV3GFS/addon</env>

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

The mediator fields (or history) can be written to disk to check exchanged fields among model components. Due to the large volume of data that will be written to the disk, it is better to keep the simulation length relatively short (i.e. couple of hours or days).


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
