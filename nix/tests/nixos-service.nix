# Runs the closure under a real systemd. nginx and ACME stay out on purpose,
# because the infrastructure's qgis.djangoApp module owns them.
{ postgresql, qgis-certification }:

let
  database = "qgis_certification";
  stateDir = "/var/lib/qgis-certification";

  serviceEnvironment = {
    DEBUG = "False";
    DOMAIN_NAME = "127.0.0.1";
    DB_NAME = database;
    DB_USER = database;
    DB_HOST = "/run/postgresql";
    MEDIA_ROOT = "${stateDir}/media";
    STATIC_ROOT = "${stateDir}/static";
    STRIPE_LIVE_MODE = "False";
    # Absent at first, so the site creates it. On a host it carries the secrets.
    DJANGO_LOCAL_SETTINGS = "${stateDir}/settings_local.py";
  };
in
{
  name = "qgis-certification-service";

  nodes.machine =
    { pkgs, ... }:
    {
      # PostgreSQL and uWSGI together need more than the default.
      virtualisation.memorySize = 2048;

      services.postgresql = {
        enable = true;
        package = postgresql;
        initialScript = pkgs.writeText "postgis.sql" ''
          \c template1
          CREATE EXTENSION postgis;
        '';
        ensureDatabases = [ database ];
        ensureUsers = [
          {
            name = database;
            ensureDBOwnership = true;
          }
        ];
      };

      users.users.${database} = {
        isSystemUser = true;
        group = database;
      };
      users.groups.${database} = { };

      systemd.services.qgis-certification-migrate = {
        description = "QGIS Certification database migration";
        wantedBy = [ "multi-user.target" ];
        requires = [ "postgresql.target" ];
        after = [ "postgresql.target" ];
        environment = serviceEnvironment;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          User = database;
          StateDirectory = "qgis-certification";
        };
        script = ''
          ${qgis-certification}/bin/${qgis-certification.manageProgram} migrate --noinput
          ${qgis-certification}/bin/${qgis-certification.manageProgram} collectstatic --noinput
        '';
      };

      systemd.services.qgis-certification = {
        description = "QGIS Certification";
        wantedBy = [ "multi-user.target" ];
        requires = [ "qgis-certification-migrate.service" ];
        after = [ "qgis-certification-migrate.service" ];
        environment = serviceEnvironment;
        serviceConfig = {
          User = database;
          StateDirectory = "qgis-certification";
          # Two workers, not the four the shipped ini asks for.
          ExecStart = ''
            ${qgis-certification}/bin/${qgis-certification.uwsgiProgram} \
              --ini ${qgis-certification.uwsgiIni} \
              --http-socket 127.0.0.1:8000 \
              --need-app \
              --workers 2 \
              --cheaper 0
          '';
        };
      };
    };

  # The login page needs no data, and it renders the webpack bundles and the
  # collected static files, so it proves the whole package works together.
  testScript = ''
    machine.wait_for_unit("qgis-certification-migrate.service")
    machine.wait_for_unit("qgis-certification.service")
    machine.wait_for_open_port(8000)

    page = machine.succeed("curl --fail --silent http://127.0.0.1:8000/en/accounts/login/")
    assert "csrfmiddlewaretoken" in page, "the login form did not render"
  '';
}
