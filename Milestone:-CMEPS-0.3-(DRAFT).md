(This page is in progress...)

This milestone is a release of the Community Mediator for Earth Prediction Systems (CMEPS) that supports coupling with NOAA's FV3GFS global atmosphere model.  The release includes a compset configuration of the Unified Forecast System (UFS) Subseasonal to Seasonal coupled application with FV3GFS, MOM6 and CICE5. The workflow is provided by the Common Infrastructure for Modeling the Earth (CIME). 

## Current Limitations and Known Bugs
Please be aware of the following limitations that we are working to address:
1. The FV3GFS repository is not publicly available so a local git repository is provided on local platforms.
2. The mediator is currently failing when attempting to write restart files. That option is turned off in order to complete the runs.
3. A snapshot tag of ESMF is needed.
4. MOM6 and FV3 must be run on separate sets of processors due to an interaction with FMS when both are called on the same processors. This is the default configuration and is preferable anyway because it allows for concurrency in the system.
5. Only the C96 atmosphere and 2/3 degree tripolar ocean/ice grid resolutions are set up.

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
$ cd ufs.s2s
$ ./case.setup
$ ./case.build

# Turn off Restarts
# NOTE: This currently required due to known issue in writing mediator restart files
$ ./xmlchange REST_OPTION=never

# Submit the Run
$ ./case.submit

# Output appears in the case run directory:
# On Cheyenne:
$ cd /glade/scratch/<user>/ufs.s2s

# On Stampede2:
$ cd $SCRATCH/ufs.s2s

# On Theia:
$ cd /scratch4/NCEPDEV/nems/noscrub/<user>/cimecases/ufs.s2s

```
