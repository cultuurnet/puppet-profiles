define profiles::media::rewrite (
  String                         $forwardingurl,
  Variant[String, Array[String]] $serveraliases = [],
  Optional[String]               $ai_watermark  = undef
)  {

  include ::profiles
  include ::profiles::apache

  $servername = $title

  # mark64 (base64url) avoids escaping the watermark url inside the rewrite rule
  $ai_watermark_parameters = $ai_watermark ? {
    undef   => '',
    default => "mark64=${regsubst(base64('encode', $ai_watermark, 'urlsafe'), '=+$', '')}&mark-w=25&mark-h=28&mark-x=7&mark-y=4&mark-fit=clip&"
  }

  realize Group['www-data']
  realize User['www-data']
  realize File['/var/www']

  profiles::apache::vhost::basic { "http://${servername}":
    documentroot  => '/var/www',
    serveraliases => $serveraliases,
    rewrites => [
      {
        'comment'      => 'Remove Dalicloud specific part of request path',
        'rewrite_cond' => '%{REQUEST_URI} ^/fis/(?:rest/|)download/ce126667652776f0e9e55160f12f5478(/.*)$',
        'rewrite_rule' => '^ - [E=IMGIX_REQUEST_URI:%1]'
      },
      {
        'comment'      => 'Pass all other request paths unaltered to Imgix',
        'rewrite_cond' => '%{REQUEST_URI} !^/fis/(?:rest/|)download/ce126667652776f0e9e55160f12f5478/.*$',
        'rewrite_rule' => '^ - [E=IMGIX_REQUEST_URI:%{REQUEST_URI}]'
      },
      {
        'comment'      => 'Remove the AI generated marker from the file name, the stored file has no marker, and add the AI watermark',
        'rewrite_cond' => '%{ENV:IMGIX_REQUEST_URI} ^(.*)\.ai\.([^./]+)$',
        'rewrite_rule' => "^ - [E=IMGIX_REQUEST_URI:%1.%2,E=WATERMARK:${ai_watermark_parameters}]"
      },
      {
        'comment'      => 'Transform parameter width',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)width=([^&]+)',
        'rewrite_rule' => '^ - [E=WIDTH:w=%1&,E=DEFAULT_FIT:fit=fill&,E=BGCOLOR:bg=FFFFFF&]'
      },
      {
        'comment'      => 'Transform parameter maxwidth',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)maxwidth=([^&]+)',
        'rewrite_rule' => '^ - [E=WIDTH:w=%1&]'
      },
      {
        'comment'      => 'Transform parameter height',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)height=([^&]+)',
        'rewrite_rule' => '^ - [E=HEIGHT:h=%1&,E=DEFAULT_FIT:fit=fill&,E=BGCOLOR:bg=FFFFFF&]'
      },
      {
        'comment'      => 'Transform parameter maxheight',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)maxheight=([^&]+)',
        'rewrite_rule' => '^ - [E=HEIGHT:h=%1&]'
      },
      {
        'comment'      => 'Transform parameter crop=auto',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)crop=auto(?:&|$)',
        'rewrite_rule' => '^ - [E=DEFAULT_FIT:fit=crop&,E=CROP:crop=entropy&,E=BGCOLOR:]'
      },
      {
        'comment'      => 'Transform parameter crop=(<x1>,<y1>,<x2>,<y2>)',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)crop=\(([0-9|,]+)\)(?:&|$)',
        'rewrite_rule' => '^ - [E=RECT:rect=%1&]'
      },
      {
        'comment'      => 'Transform parameter crop=*',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)crop=([^&]+)(?:&|$)',
        'rewrite_rule' => '^ - [E=DEFAULT_FIT:fit=crop&,E=CROP:crop=%1&,E=BGCOLOR:]'
      },
      {
        'comment'      => 'Transform parameter format',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)format=([^&]+)',
        'rewrite_rule' => '^ - [E=FORMAT:fm=%1&]'
      },
      {
        'comment'      => 'Transform parameter flip=both',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)flip=both(?:&|$)',
        'rewrite_rule' => '^ - [E=FLIP:flip=hv&]'
      },
      {
        'comment'      => 'Transform parameter flip=(h|v)',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)flip=(h|v)(?:&|$)',
        'rewrite_rule' => '^ - [E=FLIP:flip=%1&]'
      },
      {
        'comment'      => 'Transform parameter rotate',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)rotate=([^&]+)',
        'rewrite_rule' => '^ - [E=ROTATE:rot=%1&]'
      },
      {
        'comment'      => 'Transform parameter paddingWidth',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)paddingWidth=([^&]+)',
        'rewrite_rule' => '^ - [E=PAD:pad=%1&,E=BGCOLOR:bg=FFFFFF&]'
      },
      {
        'comment'      => 'Transform parameter paddingColor',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)paddingColor=([^&]+)',
        'rewrite_rule' => '^ - [E=BGCOLOR:bg=%1&]'
      },
      {
        'comment'      => 'Transform parameter bgcolor',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)bgcolor=([^&]+)',
        'rewrite_rule' => '^ - [E=BGCOLOR:bg=%1&]'
      },
      {
        'comment'      => 'Transform parameter stretch=fill',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)stretch=fill(?:&|$)',
        'rewrite_rule' => '^ - [E=FIT:fit=scale&]'
      },
      {
        'comment'      => 'Use the explicit Imgix fit mode in place of inferred modes',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)fit=([^&]+)',
        'rewrite_rule' => '^ - [E=DEFAULT_FIT:,E=FIT:fit=%1&]'
      },
      {
        'comment'      => 'Transform parameter dpr, only forwarded when requested so Imgix keeps its default of dpr=1',
        'rewrite_cond' => '%{QUERY_STRING} (?:^|&)dpr=([^&]+)',
        'rewrite_rule' => '^ - [E=DPR:dpr=%1&]'
      },
      {
        'comment'      => 'Create forwarding rule to image service',
        'rewrite_rule' => "^/(.*)$ ${forwardingurl}%{ENV:IMGIX_REQUEST_URI}?auto=compress&auto=format&%{ENV:WIDTH}%{ENV:HEIGHT}%{ENV:DEFAULT_FIT}%{ENV:CROP}%{ENV:RECT}%{ENV:FORMAT}%{ENV:FLIP}%{ENV:ROTATE}%{ENV:PAD}%{ENV:FIT}%{ENV:BGCOLOR}%{ENV:DPR}%{ENV:WATERMARK} [R=301,L]"
      }
    ]
  }
}
