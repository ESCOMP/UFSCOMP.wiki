This page describes a demonstration of the Unified Forecast System (UFS) Global Weather application with the Common Infrastructure for Modeling the Earth (CIME) workflow.  CIME is being considered as a candidate for the upcoming UFS public release and the prototype here provides a working example of a three-step workflow including a pre-processing, forecast, and post-processing step.

This prototype workflow leverages recent capabilities added to CIME that support creating more sophisticated sequences of tasks, such as model runs that include separate pre- and post-processing jobs.  These jobs can be submitted as separate jobs to a batch queuing system, including job dependencies, or a more robust workflow management system, such as Cylc.

In this demonstration workflow, the user will take several steps to download the FV3GFS code, create an experiment "case", build the code, and then submit the 3-step workflow.  The pre-processor used is CHGRES and it will read in a fixed set of inputs and produce input files for FV3GFS in C96 resolution.  Then a short global forecast is run using these inputs.  After the forecast, the post-processor, UPP, is executed to produce grib2 output.  All three workflow steps are automatically submitted to the batch system when the user runs a single command: `case.submit`.

## Limitations and Known Bugs

**Proof of concept implementation**
- This is a _proof of concept implementation_ of the global workflow and has not undergone significant testing, and does not yet meet robustness requirements required for any software release. There are a number of known issues that were intentionally not addressed in order to rapidly deliver an end-to-end workflow suitable for a high-level evaluation.

**Pre-processor, post-processor, and dependent libraries must be on the machine**
- This workflow assumes that the pre-processor, post-processor and their dependent libraries are already installed on the system. They are not downloaded or built with the model code.  Significant effort was required to install all of the dependencies.  Moreover, since building these would be time consuming, it is not recommended that all dependencies should be built using the workflow.

**Only one model resolution and initial condition supported**
- When CIME executes the CHGRES pre-processor, a hard-coded, fixed set of inputs are used and a single model resolution is supported.  Significant effort would be needed to provide flexible configuration options, such as switching to a new set of initial conditions inputs or changing the resolution.  It is also unclear whether CIME should provide interfaces to the user to control these aspects, or if the user is expected to understand how CHGRES works, and manually modify the namelist.  These same questions can be asked of the post-processor as well.

**Several namelist files and inputs are hard coded**
- The namelist and some input files for CHGRES and UPP (gfs.post) are copied in from static directories and do not take into account grid resolutions, forecast period, etc.  CIME needs to be extended to better support these namelist files.
    - *CHGRES*: The namelist file such as _config.C96.nml_ is not handled by CIME yet.
    - *FV3GFS:* Even though CIME could handle _diag\_table_, _input.nml_ and _model\_configure_ files, the files are overwritten (defined as _UGCSINPUTPATH_ in _env\_mach\_specific.xml_ file) to be consistent with the pre- and post-processing tools. There is an issue that the changes in the _diag\_table_ could lead to error in post-processing step.  
    - *gfs.post:* The namelist files such as _postxconfig-NT.txt_, _params\_grib2\_tbl\_new_ and _itaga.*_ for post-processing is not handled by CIME yet.

**Limited communication to user about workflow status**
- When the user runs the workflow, three jobs are submitted to the batch queuing system: pre-process, forecast, post-process.  However, there is currently limited information provided to the user about the status of each job. A consistent mechanism is needed to communicate back to the user information about each job in the workflow.  

## Supported Platforms

* Cheyenne/NCAR

## Prerequisites
- The user must have access to NOAA's VLab with [SSH keys set up](https://vlab.ncep.noaa.gov/code-review/#/settings/ssh-keys).  This is a temporary requirement and will go away when FV3GFS is on GitHub.


## Download, Build and Run

**To download, run and build:**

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

# Create UFS Global Weather Workflow case using the name "fv3gfs_global_app" (the user can choose any name)
$ ./create_newcase --compset UFS_Weather --res C96 --case fv3gfs_global_app --workflow-case fv3gfs_global --driver nuopc --run-unsupported

# Setup case
$ cd fv3gfs_global_app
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

# Add following file to user_nl_cpl
component_list = "ATM"

# Modify env_mach_specific.xml and add or change following items with appropriate ones
# On Cheyenne:
# <env name="UGCSINPUTPATH">/glade/scratch/turuncu/fv3gfs/fv3_gfdlmprad</env>
# <env name="CHGRES_NML">/glade/scratch/turuncu/fv3gfs/chgres.test/config.C96.nml</env>
# <env name="CHGRES_BIN">/glade/work/turuncu/UFS/UFS_UTILS/exec/chgres_cube.exe</env>
# <env name="NCEP_POST_BIN">/glade/work/turuncu/UFS/GLB_WRKF/sorc/gfs_post.fd/exec/ncep_post</env>
# <env name="LD_LIBRARY_PATH">/glade/work/turuncu/UFS/REQ_LIBS/jasper-1.900.1/lib:/usr/lib64:/glade/u/apps/ch/os/lib64:$ENV{LD_LIBRARY_PATH}</env>

# Note: You might need to copy following files to input directory (UGCSINPUTPATH)
# For chgres:
# - C96_mosaic.nc file into /INPUT
# For gfs.post:
# - postxconfig-NT.txt
# - params_grib2_tbl_new
# - itaga.012, itaga.024, itaga.036

# To submit simulation,
$ ./case.submit
```