# Make sure RUBY_VERSION matches the Ruby version in .ruby-version and Gemfile
ARG RUBY_VERSION=3.4.7

FROM ruby:$RUBY_VERSION

# Setup default directory
RUN mkdir /var/source
WORKDIR /var/source

# Install rails and bundler
RUN gem install rails bundler

COPY ./entrypoint.sh /entrypoint.sh

ENTRYPOINT [ "/entrypoint.sh" ]
