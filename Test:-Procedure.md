# Test Procedure

This document aims to give brief description about the test procudure of UFSCOMP development.

## Developer Responsiblity

1. Developer changes the code in her/his sandbox
2. Pushes all changes to the remote repository using seperate branches
	* Runs test suite and compare with beaseline
3. Submits PR with all hashes/tags linked with PR
	* Put name of UFSCOMP branch to PR
	* Put hashes of each component to the PR description if branch is not used
4. Put baseline directory into PR description and add extra information such as
	* Bit-to-bit
	* Round-off
	* namelist changes (as diff output)
	* etc.

## Tester Responsiblity

1. Create same working environment with PR 
	* Clone UFSCOMP
	* Checkout UFSCOMP branch or use hash informations that are given in PR description
	* Checkout Externals
2. Run test suite
	* NUOPC + and sub-set of MCT tests to test all components
	* SMS + ERS + (threading test after it works)
	* Optimized + Debug versions (need to introduce new indicator such as _D)
	* FV3 SMS
3. If it is necessary, create baseline under CESMDATA root
	* Tester generates the baseline
	* Only keep last three baseline
4. If tests fail
	* comment issue in PR
	* let developer about the issue
5. If tests pass
	* merge PR (currently just for CIME)
6. Modify External and merge with UFSCOMP app-cesm-cmeps
	* tag it
	* update PR with new UFSCOMP app-cesm-cmeps tag or hash
	* update PR and add new basline information, if it is necessary  