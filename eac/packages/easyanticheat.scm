;;; SPDX-FileCopyrightText: 2026 Nikita Mitasov <me@ch4og.com>
;;; SPDX-License-Identifier: GPL-3.0-or-later

(define-module (eac packages easyanticheat)
  #:use-module (gnu packages base)
  #:use-module (gnu packages bash)
  #:use-module (gnu packages freedesktop)
  #:use-module (gnu packages gcc)
  #:use-module (guix build-system copy)
  #:use-module (guix download)
  #:use-module (guix gexp)
  #:use-module (guix packages)
  #:use-module ((nonguix licenses) #:prefix license:))

(define %easyanticheat-eos-upstream
  (string-append
   "https://modules-cdn.eac-prod.on.epicgames.com/"
   "service/linux_x64/easyanticheat_eos_setup"))

(define-public easyanticheat-eos
  (package
    (name "easyanticheat-eos")
    (version "0.1.7")
    (source
     (origin
       (method url-fetch)
       (uri
        (list (string-append "https://web.archive.org/web/20261202150118id_/"
                             %easyanticheat-eos-upstream)
              %easyanticheat-eos-upstream))
       (file-name "easyanticheat_eos_setup")
       (sha256 (base32 "032qskl1ngkhhcy8a9pdb7c523riajp1n157v1z1k24v315idjpp"))))
    (build-system copy-build-system)
    (arguments
     (list #:strip-binaries? #f
           #:patch-shebangs? #f
           #:validate-runpath? #f
           #:install-plan #~'(("easyanticheat_eos_setup"
                               "libexec/easyanticheat_eos"))
           #:phases
           #~(modify-phases %standard-phases
               (add-after 'install 'install-wrapper
                 (lambda _
                   (let ((binary (string-append #$output "/libexec/easyanticheat_eos"))
                         (library (string-append #$output "/lib"))
                         (wrapper (string-append #$output "/bin/easyanticheat-eos")))
                     (chmod binary #o555)
                     (mkdir-p library)
                     (symlink #$(file-append elogind "/lib/libelogind.so.0")
                              (in-vicinity library "libsystemd.so.0"))
                     (mkdir-p (dirname wrapper))
                     (call-with-output-file wrapper
                       (lambda (port)
                         (display
                          (string-append
                           "#!" #$(file-append bash-minimal "/bin/sh") "\n"
                           "exec " #$(file-append glibc "/lib/ld-linux-x86-64.so.2")
                           " --library-path " library ":" #$gcc:lib "/lib"
                           " " binary " \"$@\"\n")
                          port)))
                     (chmod wrapper #o555)))))))
    (supported-systems '("x86_64-linux"))
    (home-page "https://www.easy.ac/")
    (synopsis "Native Easy Anti-Cheat Linux v2 daemon and setup tool")
    (description
     "This package provides Epic's unmodified Easy Anti-Cheat Linux v2
executable, which serves as both the setup tool and the daemon, with a
wrapper for Guix.")
    (license (license:nonfree "https://www.easy.ac/"))))
