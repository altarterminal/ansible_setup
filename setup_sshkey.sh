#!/bin/sh
set -eu

#####################################################################
# help
#####################################################################

print_usage_and_exit () {
  cat <<-USAGE 1>&2
Usage   : ${0##*/}
Options : -i<input path> -o<output path> -f

Prepare a ssh secret key to <output path>.

-i: Specify the input file path (default: ${HOME}/.ssh/id_rsa).
-o: Specify the output file path (default: ./ansible_sshkey).
-f: Enable the overwrite when the file already exists.
USAGE
  exit 1
}

#####################################################################
# parse
#####################################################################

opt_i="${HOME}/.ssh/id_rsa"
opt_o='./ansible_sshkey'
opt_f='no'

i=1
for arg in ${1+"$@"}
do
  case "${arg}" in
    -h|--help|--version) print_usage_and_exit ;;
    -i*)                 opt_i=${arg#-i}      ;;
    -o*)                 opt_o=${arg#-o}      ;;
    -f)                  opt_f='yes'          ;;
    *)
      echo "ERROR:${0##*/}: Invalid args." 1>&2
      exit 1
      ;;
  esac

  i=$((i + 1))
done

if [ -z "${opt_o}" ]; then
  echo "ERROR:${0##*/}: Output path must be specified." 1>&2
  exit 1
fi

INPUT_FILE=${opt_i}
KEY_FILE=${opt_o}
IS_FORCE=${opt_f}

#####################################################################
# prepare
#####################################################################

if [ "${IS_FORCE}" = 'yes' ] && [ -e "${KEY_FILE}" ]; then
  rm "${KEY_FILE}"
fi

if [ ! -f "${INPUT_FILE}" ] || [ ! -r "${INPUT_FILE}" ]; then
  echo "ERROR:${0##*/}: Invalid file specified <${INPUT_FILE}>." 1>&2
  exit 1
fi

if [ -e "${KEY_FILE}" ]; then
  echo "INFO:${0##*/}: There is already <${KEY_FILE}> and nothing is done." 1>&2
  exit
fi
#####################################################################
# main routine
#####################################################################

cp "${INPUT_FILE}" "${KEY_FILE}"

chmod 600 "${KEY_FILE}"
