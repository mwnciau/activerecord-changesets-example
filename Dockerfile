ARG RUBY_VERSION

FROM ruby:$RUBY_VERSION

ARG HOST_UID
ARG HOST_GID

# Setup default directory
RUN mkdir /var/source
WORKDIR /var/source

# Add a user and group called runner with the speified host UID and GID
RUN groupadd --force -g $HOST_GID runner
RUN useradd -ms /bin/bash --no-user-group -g $HOST_GID -u $HOST_UID runner

# Change the owner of the working directory to runner
RUN chown -R runner:runner /var/source

# Switch to the runner user
USER runner

# Install rails and bundler
RUN gem install rails bundler

COPY ./entrypoint.sh /entrypoint.sh

ENTRYPOINT [ "/entrypoint.sh" ]
