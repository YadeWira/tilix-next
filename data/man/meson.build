install_man('tilix-next.1')

po4a = find_program('po4a', required: false)

if po4a.found()

    locales = [ 'ca', 'cs', 'de', 'es', 'fr', 'hr', 'it', 'nl',
                'oc', 'pl', 'pt_BR', 'pt', 'ro', 'ru', 'sr', 'tr',
                'uk', 'zh_Hant' ]

    foreach locale : locales
        po4a_conf = configuration_data()
        po4a_conf.set('locale', locale)
        po4a_conf.set('pot', meson.current_source_dir() / 'po' / 'tilix-next.1.man.pot')
        po4a_conf.set('po', meson.current_source_dir() / 'po' / (locale + '.man.po'))
        po4a_conf.set('master', meson.current_source_dir() / 'tilix-next.1')
        po4a_conf.set('localized', meson.current_build_dir() / locale / 'man1' / 'tilix-next.1')
        po4a_cfg = configure_file(
            input: 'po4a.cfg.in',
            output: 'po4a-' + locale + '.cfg',
            configuration: po4a_conf
        )
        custom_target('man_' + locale,
            output: locale,
            input: [ 'tilix-next.1', 'po/' + locale + '.man.po' ],
            command: [ po4a, '--keep', '0', '--no-update', po4a_cfg ],
            install: true,
            install_dir: get_option('mandir')
        )
    endforeach

endif
