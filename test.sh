#!/bin/bash
set -e

MODE=$1

if [ "$MODE" == "base" ]; then
    echo "Running Baseline Tests (Excluding known flakes)..."

    pytest \
      --ignore=tests/test_challenge.py \
      --ignore=tests/test_multi_body_errors.py \
      --ignore=tests/test_openapi_examples.py \
      --ignore=tests/test_tutorial/test_path_params/test_tutorial005.py \
      --ignore=tests/test_tutorial/test_query_params_str_validations/test_tutorial010.py \
      --ignore=tests/test_tutorial/test_query_params_str_validations/test_tutorial010_an.py \
      --ignore=tests/test_tutorial/test_query_params_str_validations/test_tutorial010_an_py310.py \
      --ignore=tests/test_tutorial/test_query_params_str_validations/test_tutorial010_an_py39.py \
      --ignore=tests/test_tutorial/test_query_params_str_validations/test_tutorial010_py310.py \
      --ignore=tests/test_tutorial/test_security/test_tutorial005.py \
      --ignore=tests/test_tutorial/test_security/test_tutorial005_an.py \
      --ignore=tests/test_tutorial/test_security/test_tutorial005_an_py310.py \
      --ignore=tests/test_tutorial/test_security/test_tutorial005_an_py39.py \
      --ignore=tests/test_tutorial/test_security/test_tutorial005_py310.py \
      --ignore=tests/test_tutorial/test_security/test_tutorial005_py39.py \
      tests/

elif [ "$MODE" == "new" ]; then
    echo "Running Challenge Tests (Should FAIL initially)..."
    # Run ONLY the new test file
    pytest tests/test_challenge.py
else
    echo "Usage: ./test.sh {base|new}"
    exit 1
fi