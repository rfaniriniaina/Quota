#!/bin/bash

MAIL="frabenjarisoa14@gmail.com"
PATH="rapquota.sh"

#initialisation quotas
sudo quotacheck -cugm /home1
sudo quotacheck -cugm /data
sudo quotaon /home1
sudo quotaon /data

#quotas user
for user in $(awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' /etc/passwd); do
    #/data : inodes
    sudo setquota -u "$user" 0 0 700 800 /data
    #/home1 : blocs
    sudo setquota -u "$user" 600 700 0 0 /home1
done

#quotas group
for group in $(awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' /etc/group); do
    sudo setquota -g "$group" 0 0 700 800 /data
    sudo setquota -g "$group" 600 700 0 0 /home1 
done


#rapport 
{
    echo "Rapport du jour $(date)"
    for user in for user in $(awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' /etc/passwd); do
        echo "$user sur /data"
        quotadata=$(sudo repquota-u /data | grep "^$user")
        echo "$quotadata"

        inode=$(echo $quotadata | awk '{print $5}')
        soft_inode=$(echo $quotadata | awk '{print $6}')

        if [ "$inode" -gt "$soft_inode" ]; then
            echo "$user, vous avez dépassé votre quota d'inodes sur /data."
        fi

        echo "$user sur /home"
        quotahome=$(sudo repquota -u /home | grep "^$user") 
        echo "$quotahome"

        block=$(echo $quotahome | awk '{print $2}')
        soft_block=$(echo $quotahome | awk '{print $3}')

        if [ "$block" -gt "$soft_block" ]; then
            echo "$user, vous avez dépassé votre quota de blocks sur /home1."
        fi    
    done

    for group in $(awk -F: '$3 >= 1000 && $3 < 65534 {print $1}' /etc/group); do
        echo "$group sur /data"
        quotadata=$(sudo repquota-g /data | grep "^$group")
        echo "$quotadata"

        inode=$(echo $quotadata | awk '{print $5}')
        soft_inode=$(echo $quotadata | awk '{print $6}')

        if [ "$inode" -gt "$soft_inode" ]; then
            echo "$group, vous avez dépassé votre quota d'inodes sur /data."
        fi

        echo "$group sur /home"
        quotahome=$(sudo repquota -u /home | grep "^$group") 
        echo "$quotahome"

        block=$(echo $quotahome | awk '{print $2}')
        soft_block=$(echo $quotahome | awk '{print $3}')

        if [ "$block" -gt "$soft_block" ]; then
            echo "$group, vous avez dépassé votre quota de blocks sur /home1."
        fi    
    done
    
    echo "Pour resumer,"
    sudo repquota -a /data
    sudo repquota -a /home1

} | mail -s "Rapport quotidien des quotas de /home1 et /data" "$MAIL"

cron_exec() {
    trav="$1"
    crontab -l 2>/dev/null | grep -F "$trav" >/dev/null
    if [ $? -ne 0 ]; then
        (crontab -l 2>/dev/null; echo "$trav") | crontab -
    fi
}

cron_exec "0 9 * * 0 $PATH"
cron_exec "0 8 * * * $PATH"

 