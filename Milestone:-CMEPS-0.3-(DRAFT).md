(This page is in progress...)

This milestone is a release of the Community Mediator for Earth Prediction Systems (CMEPS) that supports coupling with NOAA's FV3GFS global atmosphere model.  The release includes a compset configuration of the Unified Forecast System (UFS) Subseasonal to Seasonal coupled application with FV3GFS, MOM6 and CICE5. The workflow is provided by the Common Infrastructure for Modeling the Earth (CIME). 

## Current Limitations and Known Bugs
Please be aware of the following limitations that we are working to address:
1. The FV3GFS repository is not publicly available so a local git repository is provided on local platforms.
2. Only the C96 atmosphere and 2/3 degree tripolar ocean/ice grid resolutions are set up.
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
$ ./create_newcase --compset UFS_S2S --res C96_t061 --case ufs.s2s  \ 
     --driver nuopc --run-unsupported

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

# Re-submit job with warm start run sequence using mediator restart
$ cd /path/to/UFSCOMP/cime/script/ufs.s2s  # back to your case root
$ ./xmlchange CONTINUE_RUN=TRUE
$ ./xmlchange STOP_OPTION=ndays
$ ./xmlchange STOP_N=5
$ ./case.submit
```

## FAQ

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
