#!/bin/sh
set -eu

#####################################################################
# help
#####################################################################

print_usage_and_exit () {
  cat <<-USAGE 1>&2
Usage   : ${0##*/}
Options : -e<env path> -c<config path> -k<sshkey path> -o<out name>
          -i<existing sshkey path> -f

Prepare the whole ansible setting.
Output the script name to stdout to enable it when you source.

-e: Specify the output virtual env path (default: ./ansible_venv)
-c: Specify the output config file path (default: ./ansible.cfg)
-k: Specify the output ssh secret key path (default: ./ansible_sshkey)
-o: Specify the output file name to enable ansible (default: ./activate_ansible.sh)
-i: Specify the input ssh secret key path (default: ${HOME}/.ssh/id_rsa).
-f: Enable force re-setup (delete the existing).
USAGE
  exit 1
}

#####################################################################
# parse
#####################################################################

opt_e='./ansible_venv'
opt_c='./ansible.cfg'
opt_k='./ansible_sshkey'
opt_o='./activate_ansible.sh'
opt_i="${HOME}/.ssh/id_rsa"
opt_f='no'

i=1
for arg in ${1+"$@"}
do
  case "${arg}" in
    -h|--help|--version) print_usage_and_exit ;;
    -e*)                 opt_e=${arg#-e}      ;;
    -c*)                 opt_c=${arg#-c}      ;;
    -k*)                 opt_k=${arg#-k}      ;;
    -o*)                 opt_o=${arg#-o}      ;;
    -i*)                 opt_i=${arg#-i}      ;;
    -f*)                 opt_f='yes'          ;;
    *)
      echo "ERROR:${0##*/}: Invalid args." 1>&2
      exit 1
      ;;
  esac

  i=$((i + 1))
done

if [ -z "${opt_e}" ]; then
  echo "ERROR:${0##*/}: Virtual environment path must be specified." 1>&2
  exit 1
fi

if [ -z "${opt_c}" ]; then
  echo "ERROR:${0##*/}: Config path must be specified." 1>&2
  exit 1
fi

if [ -z "${opt_k}" ]; then
  echo "ERROR:${0##*/}: ssh key path must be specified." 1>&2
  exit 1
fi

if [ -z "${opt_o}" ]; then
  echo "ERROR:${0##*/}: Output file name must be specified." 1>&2
  exit 1
fi

if [ -z "${opt_i}" ]; then
  echo "ERROR:${0##*/}: Existing ssh key path must be specified." 1>&2
  exit 1
fi


ENV_PATH=${opt_e}
CONFIG_PATH=${opt_c}
KEY_PATH=${opt_k}
OUT_FILE=${opt_o}
INPUT_KEY_PATH=${opt_i}
IS_FORCE=${opt_f}

#####################################################################
# setting
#####################################################################

THIS_DIR=$(dirname "$0")

if [ "${IS_FORCE}" = 'yes' ]; then
  FORCE_OPTION='-f'
else
  FORCE_OPTION=''
fi

#####################################################################
# main routine
#####################################################################

if ! "${THIS_DIR}/setup_command.sh" -o"${ENV_PATH}" ${FORCE_OPTION}; then
  echo "ERROR:${0##*/}: Setup command failed." 1>&2
  exit 1
fi

if ! "${THIS_DIR}/setup_config.sh" -o"${CONFIG_PATH}" ${FORCE_OPTION}; then
  echo "ERROR:${0##*/}: Setup config failed." 1>&2
  exit 1
fi

if ! "${THIS_DIR}/setup_sshkey.sh" -o"${KEY_PATH}" ${FORCE_OPTION} -i"${INPUT_KEY_PATH}"; then
  echo "ERROR:${0##*/}: Setup sshkey failed." 1>&2
  exit 1
fi

#####################################################################
# post
#####################################################################

{
  echo '. '"$(realpath "${ENV_PATH}/bin/activate")"
  echo 'export ANSIBLE_CONFIG='"$(realpath "${CONFIG_PATH}")"
  echo 'export ANSIBLE_PRIVATE_KEY_FILE='"$(realpath "${KEY_PATH}")"
} >"${OUT_FILE}"

realpath "${OUT_FILE}"
