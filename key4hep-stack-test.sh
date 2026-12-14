package: key4hep-stack-test
version: "1"
description: Key4hep's stack test - EDM4hep from Python, a k4run event loop and a CLD simulation with ddsim (bits build --run-tests)
requires:
  - key4hep
build_requires:
  - bits-recipe-tools
  - "GCC-Toolchain:(?!osx)"   # the stack's libstdc++, also when the packages it tests are reused
  - CMake
license: Apache-2.0
---
#!/bin/bash -e
##############################
. $(bits-include BitsRecipe)
##############################
MODULE_OPTIONS="--none"
##############################
function Prepare() { true; }   # no sources: the stack it tests is its requirements

# Under bits build --run-tests only, offline: an EDM4hep collection from Python, an empty
# k4run event loop, and two muons through CLD (CLD_o2_v08, as k4geo's own ddsim test)
# with ddsim, DD4hep and Geant4 (its data from its geant4.sh); each a ctest test, as
# scripts (ctest splits a command's arguments at semicolons). Its hash changes with any
# package of the stack, so it is tested again whenever one does.
function UnitTest() {
  [ -n "${BITS_RUN_TESTS:-}" ] || return 0
  # What the modulefiles set and init.sh does not: the headers cling loads (edm4hep's
  # Python), k4geo's geometries, and DD4hepINSTALL, which the CLD compact files include.
  export ROOT_INCLUDE_PATH="${PODIO_ROOT:?}/include:${EDM4HEP_ROOT:?}/include:${DD4HEP_ROOT:?}/include${ROOT_INCLUDE_PATH:+:$ROOT_INCLUDE_PATH}"
  export K4GEO="${K4GEO:-${K4GEO_ROOT:?}/share/k4geo}" DD4hepINSTALL="${DD4hepINSTALL:-$DD4HEP_ROOT}"
  mkdir -p stack && cat > stack/edm4hep.py << 'EDM' &&
import podio, edm4hep
c = edm4hep.MCParticleCollection()
c.create().setPDG(13)
assert len(c) == 1, len(c)
EDM
  cat > stack/loop.py << 'LOOP' &&
from Configurables import ApplicationMgr
ApplicationMgr(EvtSel="NONE", EvtMax=3, TopAlg=[])
LOOP
  cat > stack/ddsim.sh << 'SIM' &&
. "$GEANT4_ROOT/bin/geant4.sh"
ddsim --compactFile "$K4GEO/FCCee/CLD/compact/CLD_o2_v08/CLD_o2_v08.xml" --enableGun \
      --gun.particle mu- --gun.energy "10*GeV" --gun.distribution uniform \
      --numberOfEvents 2 --outputFile sim.root
test -s sim.root
SIM
  cat > stack/CMakeLists.txt << 'STACK' &&
cmake_minimum_required(VERSION 3.16)
project(Key4hepStackTest NONE)
enable_testing()
add_test(NAME EDM4hep COMMAND python ${CMAKE_SOURCE_DIR}/edm4hep.py)
add_test(NAME k4runEventLoop COMMAND k4run ${CMAKE_SOURCE_DIR}/loop.py)
add_test(NAME ddsimCLD COMMAND bash -e ${CMAKE_SOURCE_DIR}/ddsim.sh)
STACK
  cmake -S stack -B stack/build &&
  ctest --test-dir stack/build --output-on-failure --no-tests=error --timeout "${BITS_TEST_TIMEOUT:-1500}" \
    ${BITS_TEST_RESULTS:+--output-junit "$BITS_TEST_RESULTS/junit.xml"}
}
