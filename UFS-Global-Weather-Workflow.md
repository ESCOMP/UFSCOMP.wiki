This page describes a demonstration of the Unified Forecast System (UFS) Global Weather application with the Common Infrastructure for Modeling the Earth (CIME) workflow.  CIME is being considered as a candidate for the upcoming UFS public release and the prototype here provides a limited working example of a three-step workflow including a pre-processing, forecast, and post-processing step.

To clone UFSCOMP umbrella repository, checkout its components and run:

```
$ git clone https://github.com/ESCOMP/UFSCOMP.git
$ cd UFSCOMP

# To checkout the global weather workflow application:
$ git checkout app_fv3gfs

# Set GIT_AUTHOR_NAME environment variable as Vlab user name
$ export GIT_AUTHOR_NAME=ufuk.turuncoglu

# Check out all model components and CIME
$ ./manage_externals/checkout_externals

# Go to CIME scripts directory
$ cd cime/scripts

# If it is different from the default one, set the PROJECT environment variable and replace PROJECT ID with an appropriate project number 
# Bourne shell (sh, ksh, bash, sh)
$ export PROJECT=[PROJECT ID]
# C shell (csh, tcsh)
$ setenv PROJECT [PROJECT ID]

# Create UFS Global Weather Workflow case using the name "global_workflow" (the user can choose any name)
$ ./create_newcase --compset GLOBAL_WORKFLOW --res C96 --case global_workflow --driver nuopc --run-unsupported

# Setup case
$ cd global_workflow
$ ./case.setup

# Build it (standalone FV3GFS)
$ ./case.build

# Change configuration options such as start time, wall clock limit for schedular, simulation time
$ ./xmlchange DOUT_S=FALSE
$ ./xmlchange STOP_OPTION=nhours
$ ./xmlchange STOP_N=36
$ ./xmlchange RUN_REFDATE=2016-10-03
$ ./xmlchange RUN_STARTDATE=2016-10-03
$ ./xmlchange JOB_WALLCLOCK_TIME=00:30:00
$ ./xmlchange USER_REQUESTED_WALLTIME=00:30:00
$ ./xmlchange PRERUN_SCRIPT="`./xmlquery -p RUNDIR | awk '{print $2}'`/chgres_cube.sh"

# Add following file to user_nl_cpl
component_list = "ATM"

# Modify env_mach_specific.xml and add or change following items with appropriate ones
# On Cheyenne:
# <env name="UGCSINPUTPATH">/glade/scratch/turuncu/fv3gfs/fv3_gfdlmprad</env>
# <env name="CHGRES_BIN">/glade/work/turuncu/UFS/UFS_UTILS/exec/chgres_cube.exe</env>
# <env name="CHGRES_NPROC">36</env>

# Note: You might need to copy C96_mosaic.nc file into fv3_gfdlmprad/INPUT directory

# To submit simulation,
$ ./case.submit
```